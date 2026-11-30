<?php

namespace Tests\Unit;

use App\Rules\ValidRfc;
use PHPUnit\Framework\Attributes\TestDox;
use PHPUnit\Framework\TestCase;

class ValidRfcRuleTest extends TestCase
{
    #[TestDox('Acepta el RFC válido completo: EKU9003173C9')]
    public function test_accepts_EKU9003173C9(): void
    {
        $this->assertSame([], $this->validationErrors('EKU9003173C9'));
    }

    public function test_rejects_an_invalid_rfc_format(): void
    {
        $this->assertSame(
            ['El formato del :attribute es inválido.'],
            $this->validationErrors('GODE561231GR')
        );
    }

    public function test_rejects_a_nonexistent_date_in_the_rfc(): void
    {
        $this->assertSame(
            ['El :attribute contiene una fecha de nacimiento/creación inexistente.'],
            $this->validationErrors('GODE560231GR8')
        );
    }

    #[TestDox('Rechaza el RFC no válido completo: AAA010101AAA')]
    public function test_rejects_AAA010101AAA(): void
    {
        $this->assertSame(
            ['El :attribute es falso. No aprueba el algoritmo criptográfico del SAT.'],
            $this->validationErrors('AAA010101AAA')
        );
    }

    private function validationErrors(mixed $value): array
    {
        $errors = [];

        (new ValidRfc())->validate('rfc', $value, function (string $message) use (&$errors): void {
            $errors[] = $message;
        });

        return $errors;
    }
}
