<x-app-layout>
    @php
    $rutasPosibles = [
    public_path('downloads/vera-v1.2.4.apk'),
    public_path('vera-1.2.4.apk'),
    ];
    $apkFullPath = collect($rutasPosibles)->first(fn ($ruta) => file_exists($ruta));
    $apkUrl = route('apk.download');
    $apkSizeMb = $apkFullPath ? number_format(filesize($apkFullPath) / 1048576, 1) . ' MB' : 'APK';
    @endphp

    <div class="py-10 px-4 sm:px-6 max-w-3xl mx-auto text-slate-300">
        <div class="bg-slate-800 border border-slate-700 rounded-2xl p-6 sm:p-8 shadow-xl">

            <!-- Encabezado breve -->
            <div class="flex items-start justify-between gap-4 border-b border-slate-700 pb-5 mb-6">
                <div>
                    <div class="flex items-center gap-2.5">
                        <h1 class="text-xl sm:text-2xl font-bold text-white">Vera Pocket</h1>
                        <span class="px-2.5 py-0.5 text-[11px] font-semibold rounded-full bg-emerald-500/15 text-emerald-400 border border-emerald-500/30">
                            Android · {{ $apkSizeMb }}
                        </span>
                    </div>
                    <p class="text-xs sm:text-sm text-slate-400 mt-1">
                        App móvil oficial de <strong>Vera ERP</strong> para consultar finanzas, comprobantes CFDI 4.0 y asesoría fiscal con Vera AI en tiempo real.
                    </p>
                </div>

                <a href="{{ route('dashboard') }}" class="text-xs text-slate-400 hover:text-white transition shrink-0">
                    ← Volver
                </a>
            </div>

            <!-- Centro: QR Protagonista + Pasos Minimalistas -->
            <div class="grid grid-cols-1 sm:grid-cols-12 gap-6 items-center">

                <!-- Columna QR -->
                <div class="sm:col-span-5 flex flex-col items-center text-center">
                    <div class="bg-white p-5 rounded-xl shadow-md inline-block">
                        <div id="vera-apk-qr"></div>
                    </div>

                    <a href="{{ $apkUrl }}"
                        class="mt-4 w-full inline-flex items-center justify-center gap-1.5 px-4 py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-semibold transition">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" d="M4 16v1a3 3 0 003 3h10a3 3 0 003-3v-1m-4-4l-4 4m0 0l-4-4m4 4V4" />
                        </svg>
                        Descargar APK
                    </a>
                    <span class="text-[11px] text-slate-500 mt-1.5">{{ request()->getHost() }}</span>
                </div>

                <!-- Columna Pasos -->
                <div class="sm:col-span-7 space-y-4">
                    <h2 class="text-sm font-semibold text-white uppercase tracking-wider">Instalación en 4 pasos</h2>

                    <ol class="space-y-2.5 text-xs sm:text-sm text-slate-300">
                        <li class="flex items-start gap-2.5">
                            <span class="w-5 h-5 rounded-full bg-emerald-500/20 text-emerald-400 font-bold text-xs flex items-center justify-center shrink-0 mt-0.5">1</span>
                            <span><strong>Escanea el QR</strong> con tu teléfono Android y verifica que el enlace pertenezca a <span class="text-emerald-400">{{ request()->getHost() }}</span>.</span>
                        </li>
                        <li class="flex items-start gap-2.5">
                            <span class="w-5 h-5 rounded-full bg-emerald-500/20 text-emerald-400 font-bold text-xs flex items-center justify-center shrink-0 mt-0.5">2</span>
                            <span><strong>Descarga el instalador</strong> pulsando <em>"Descargar de todos modos"</em> si el navegador muestra un aviso preventivo.</span>
                        </li>
                        <li class="flex items-start gap-2.5">
                            <span class="w-5 h-5 rounded-full bg-emerald-500/20 text-emerald-400 font-bold text-xs flex items-center justify-center shrink-0 mt-0.5">3</span>
                            <span><strong>Autoriza e instala</strong> activando <em>"Permitir desde esta fuente"</em> en Android cuando el sistema lo solicite.</span>
                        </li>
                        <li class="flex items-start gap-2.5">
                            <span class="w-5 h-5 rounded-full bg-emerald-500/20 text-emerald-400 font-bold text-xs flex items-center justify-center shrink-0 mt-0.5">4</span>
                            <span><strong>Inicia sesión</strong> con tu cuenta ya creada en la plataforma web y acepta el aviso de privacidad.</span>
                        </li>
                    </ol>
                </div>
            </div>

            <!-- Nota compacta de seguridad y permisos -->
            <div class="mt-6 pt-5 border-t border-slate-700/80 bg-slate-900/60 rounded-xl p-4 text-xs text-slate-400 space-y-1.5">
                <p class="font-semibold text-slate-200 flex items-center gap-1.5">
                    <svg class="w-4 h-4 text-emerald-400 shrink-0" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z" />
                    </svg>
                    Seguridad y permisos del dispositivo
                </p>
                <ul class="list-disc list-inside space-y-1 text-[11px] sm:text-xs">
                    <li><strong>Avisos de Android / Play Protect:</strong> Al descargarse fuera de Google Play, Android pedirá confirmar la instalación; pulsa <em>"Instalar de todos modos"</em>.</li>
                    <li><strong>Permisos mínimos:</strong> Vera Pocket <strong>solo usa Internet</strong>. No solicita cámara, micrófono, GPS, contactos, SMS ni almacenamiento.</li>
                </ul>
            </div>

        </div>
    </div>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const qrContainer = document.getElementById('vera-apk-qr');
            if (qrContainer && typeof QRCode !== 'undefined') {
                qrContainer.innerHTML = '';
                new QRCode(qrContainer, {
                    text: @json($apkUrl),
                    width: 230,
                    height: 230,
                    colorDark: "#000000",
                    colorLight: "#ffffff",
                    correctLevel: QRCode.CorrectLevel.M
                });
            }
        });
    </script>
</x-app-layout>