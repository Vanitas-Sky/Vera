<?php

namespace Tests\Unit;

use App\Models\Employee;
use App\Models\EmployeeDeduction;
use App\Services\PayrollCalculatorService;
use Illuminate\Database\Eloquent\Collection;
use PHPUnit\Framework\Attributes\TestDox;
use PHPUnit\Framework\TestCase;

class PayrollCalculationTest extends TestCase
{
    private PayrollCalculatorService $calculator;

    protected function setUp(): void
    {
        parent::setUp();

        $this->calculator = new PayrollCalculatorService();
    }

    #[TestDox('Calcula una nómina mensual de $20,000 y desgloza sus retenciones legales')]
    public function test_calculates_monthly_salary_and_legal_withholdings(): void
    {
        $result = $this->calculator->calculatePayroll($this->employee(20000, 'mensual'));
        $this->report('Nómina mensual', [
            'salario_base_mensual' => 20000.0,
            'periodicidad' => 'mensual',
        ], $result);

        $this->assertSame(20000.0, $result['gross_salary']);
        $this->assertSame(2383.65, $result['isr_retention']);
        $this->assertSame(539.57, $result['imss_retention']);
        $this->assertSame(0.0, $result['total_custom_deductions']);
        $this->assertSame([], $result['custom_deductions']);
        $this->assertSame(17076.78, $result['net_salary']);
        $this->assertSame('Mensual', $result['period_type']);
    }

    #[TestDox('Prorratea un sueldo mensual de $20,000 para pago quincenal y semanal')]
    public function test_prorates_salary_and_withholdings_for_quincenal_and_semanal_payrolls(): void
    {
        $quincenal = $this->calculator->calculatePayroll($this->employee(20000, 'quincenal'));
        $semanal = $this->calculator->calculatePayroll($this->employee(20000, 'semanal'));
        $this->report('Nómina quincenal', [
            'salario_base_mensual' => 20000.0,
            'periodicidad' => 'quincenal',
        ], $quincenal);
        $this->report('Nómina semanal', [
            'salario_base_mensual' => 20000.0,
            'periodicidad' => 'semanal',
        ], $semanal);

        $this->assertSame(10000.0, $quincenal['gross_salary']);
        $this->assertSame(1204.26, $quincenal['isr_retention']);
        $this->assertSame(270.06, $quincenal['imss_retention']);
        $this->assertSame(8525.68, $quincenal['net_salary']);
        $this->assertSame('Quincenal', $quincenal['period_type']);

        $this->assertSame(4605.26, $semanal['gross_salary']);
        $this->assertSame(548.87, $semanal['isr_retention']);
        $this->assertSame(124.24, $semanal['imss_retention']);
        $this->assertSame(3932.15, $semanal['net_salary']);
        $this->assertSame('Semanal', $semanal['period_type']);
    }

    #[TestDox('No retiene ISR ni IMSS cuando el sueldo mensual no supera el salario mínimo')]
    public function test_exempts_salary_at_or_below_the_minimum_wage_from_legal_withholdings(): void
    {
        $result = $this->calculator->calculatePayroll($this->employee(9000, 'mensual'));
        $this->report('Exención por salario mínimo', [
            'salario_base_mensual' => 9000.0,
            'periodicidad' => 'mensual',
        ], $result);

        $this->assertSame(9000.0, $result['gross_salary']);
        $this->assertSame(0.0, $result['isr_retention']);
        $this->assertSame(0.0, $result['imss_retention']);
        $this->assertSame(9000.0, $result['net_salary']);
    }

    #[TestDox('Aplica el subsidio al empleo al calcular el ISR de un sueldo mensual elegible')]
    public function test_applies_employment_subsidy_when_salary_is_eligible(): void
    {
        $isr = $this->calculator->calculateISR(11000, 'mensual');
        $breakdown = $this->calculator->getIsrBreakdown(11000);
        $this->report('ISR con subsidio al empleo', [
            'salario_del_periodo' => 11000.0,
            'periodicidad' => 'mensual',
        ], [
            'isr_retenido' => $isr,
            'desglose_isr' => $breakdown,
        ]);

        $this->assertSame(302.17, $isr);
        $this->assertSame(535.65, $breakdown['subsidy_applied']);
        $this->assertSame(302.17, $breakdown['total_isr']);
        $this->assertFalse($breakdown['is_minimum_wage']);
    }

    #[TestDox('Limita el salario base de cotización al tope de 25 UMA para calcular el IMSS')]
    public function test_caps_imss_salary_base_at_25_uma(): void
    {
        $imss = $this->calculator->calculateIMSS(1000000, 'mensual');
        $this->report('Tope de cotización IMSS', [
            'salario_del_periodo' => 1000000.0,
            'periodicidad' => 'mensual',
            'tope_sbc_diario' => 117.31 * 25,
        ], ['imss_retenido' => $imss]);

        $this->assertSame(2431.27, $imss);
    }

    #[TestDox('Calcula y desglosa deducciones porcentuales, fijas, netas y en VSM')]
    public function test_calculates_custom_deductions_and_final_net_pay(): void
    {
        $employee = $this->employee(20000, 'mensual', [
            $this->deduction('D001', 'percentage_gross', 10, 'Pensión sobre bruto'),
            $this->deduction('D002', 'fixed', 1000, 'Préstamo'),
            $this->deduction('D003', 'percentage_net', 10, 'Pensión alimenticia'),
            $this->deduction('D004', 'vsm', 1, 'Crédito Infonavit'),
        ]);

        $result = $this->calculator->calculatePayroll($employee);
        $this->report('Deducciones personalizadas', [
            'salario_base_mensual' => 20000.0,
            'periodicidad' => 'mensual',
            'deducciones_configuradas' => [
                ['tipo' => 'percentage_gross', 'monto' => 10.0, 'descripcion' => 'Pensión sobre bruto'],
                ['tipo' => 'fixed', 'monto' => 1000.0, 'descripcion' => 'Préstamo'],
                ['tipo' => 'percentage_net', 'monto' => 10.0, 'descripcion' => 'Pensión alimenticia'],
                ['tipo' => 'vsm', 'monto' => 1.0, 'descripcion' => 'Crédito Infonavit'],
            ],
        ], $result);

        $this->assertSame([
            [
                'sat_key' => 'D001',
                'description' => 'Pensión sobre bruto',
                'amount' => 2000.0,
            ],
            [
                'sat_key' => 'D002',
                'description' => 'Préstamo',
                'amount' => 1000.0,
            ],
            [
                'sat_key' => 'D003',
                'description' => 'Pensión alimenticia',
                'amount' => 1707.68,
            ],
            [
                'sat_key' => 'D004',
                'description' => 'Crédito Infonavit',
                'amount' => 3079.62,
            ],
        ], $result['custom_deductions']);
        $this->assertSame(7787.30, $result['total_custom_deductions']);
        $this->assertSame(9289.48, $result['net_salary']);
    }

    #[TestDox('Prorratea una deducción fija mensual según la periodicidad de pago')]
    public function test_prorates_fixed_deduction_for_quincenal_and_semanal_payrolls(): void
    {
        $deductions = [$this->deduction('D001', 'fixed', 1000, 'Préstamo')];
        $quincenal = $this->calculator->calculatePayroll(
            $this->employee(20000, 'quincenal', $deductions)
        );
        $semanal = $this->calculator->calculatePayroll(
            $this->employee(20000, 'semanal', $deductions)
        );
        $this->report('Prorrateo de deducción fija quincenal', [
            'deduccion_fija_mensual' => 1000.0,
            'salario_base_mensual' => 20000.0,
            'periodicidad' => 'quincenal',
        ], $quincenal);
        $this->report('Prorrateo de deducción fija semanal', [
            'deduccion_fija_mensual' => 1000.0,
            'salario_base_mensual' => 20000.0,
            'periodicidad' => 'semanal',
        ], $semanal);

        $this->assertSame(500.0, $quincenal['total_custom_deductions']);
        $this->assertSame(8025.68, $quincenal['net_salary']);
        $this->assertSame(230.26, $semanal['total_custom_deductions']);
        $this->assertSame(3701.89, $semanal['net_salary']);
    }

    private function report(string $scenario, array $input, array $result): void
    {
        $report = json_encode([
            'escenario' => $scenario,
            'entrada' => $input,
            'respuesta' => $result,
        ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_PRESERVE_ZERO_FRACTION);

        if ($report === false) {
            self::fail('No se pudo generar el reporte de resultados de nómina.');
        }

        fwrite(STDERR, "\n[DETALLE DE PRUEBA]\n{$report}\n");
    }

    private function employee(float $monthlySalary, string $periodicity, array $deductions = []): Employee
    {
        $employee = new Employee([
            'base_salary' => $monthlySalary,
            'periodicity' => $periodicity,
        ]);
        $employee->setRelation('activeDeductions', new Collection($deductions));

        return $employee;
    }

    private function deduction(string $satKey, string $type, float $amount, string $description): EmployeeDeduction
    {
        return new EmployeeDeduction([
            'sat_key' => $satKey,
            'description' => $description,
            'amount_type' => $type,
            'amount' => $amount,
            'is_active' => true,
        ]);
    }
}
