<x-app-layout>
    <x-slot name="header">
        <h2 class="font-semibold text-xl text-gray-800 dark:text-gray-200 leading-tight">
            {{ __('Profile') }}
        </h2>
    </x-slot>

    <div class="py-12">
        <div class="max-w-7xl mx-auto sm:px-6 lg:px-8 space-y-6">
            <div class="p-4 sm:p-8 bg-white dark:bg-gray-800 shadow sm:rounded-lg">
                <div class="max-w-xl">
                    @include('profile.partials.update-profile-information-form')
                </div>
            </div>

            <section class="p-4 sm:p-8 bg-white dark:bg-gray-800 shadow sm:rounded-lg" aria-labelledby="geolocation-heading">
                <div class="max-w-xl space-y-4">
                    <div>
                        <h3 id="geolocation-heading" class="text-lg font-medium text-gray-900 dark:text-gray-100">
                            Prueba de geolocalización
                        </h3>
                        <p class="mt-1 text-sm text-gray-600 dark:text-gray-400">
                            La ubicación solo se solicita cuando pulsas el botón. El navegador te pedirá permiso;
                            las coordenadas se muestran aquí y no se guardan ni se envían.
                        </p>
                    </div>

                    <button
                        id="geolocation-request-button"
                        type="button"
                        class="inline-flex items-center px-4 py-2 bg-gray-800 dark:bg-gray-200 border border-transparent rounded-md font-semibold text-xs text-white dark:text-gray-800 uppercase tracking-widest hover:bg-gray-700 dark:hover:bg-white focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2 dark:focus:ring-offset-gray-800 transition ease-in-out duration-150"
                    >
                        Obtener mi ubicación
                    </button>

                    <p id="geolocation-status" class="text-sm text-gray-600 dark:text-gray-400" role="status" aria-live="polite">
                        Aún no se ha solicitado acceso a la ubicación.
                    </p>
                    <dl id="geolocation-result" class="hidden space-y-1 text-sm text-gray-700 dark:text-gray-300" aria-live="polite">
                        <div>
                            <dt class="inline font-medium">Latitud:</dt>
                            <dd id="geolocation-latitude" class="inline"></dd>
                        </div>
                        <div>
                            <dt class="inline font-medium">Longitud:</dt>
                            <dd id="geolocation-longitude" class="inline"></dd>
                        </div>
                        <div>
                            <dt class="inline font-medium">Precisión:</dt>
                            <dd id="geolocation-accuracy" class="inline"></dd>
                        </div>
                    </dl>
                </div>
            </section>

            <div class="p-4 sm:p-8 bg-white dark:bg-gray-800 shadow sm:rounded-lg">
                <div class="max-w-xl">
                    @include('profile.partials.update-password-form')
                </div>
            </div>

            <div class="p-4 sm:p-8 bg-white dark:bg-gray-800 shadow sm:rounded-lg">
                <div class="max-w-xl">
                    @include('profile.partials.delete-user-form')
                </div>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function () {
            const button = document.getElementById('geolocation-request-button');
            const status = document.getElementById('geolocation-status');
            const result = document.getElementById('geolocation-result');

            button.addEventListener('click', function () {
                result.classList.add('hidden');

                if (!navigator.geolocation) {
                    status.textContent = 'Este navegador no admite geolocalización.';
                    return;
                }

                button.disabled = true;
                status.textContent = 'Esperando permiso y ubicación del navegador...';

                navigator.geolocation.getCurrentPosition(
                    function (position) {
                        document.getElementById('geolocation-latitude').textContent =
                            position.coords.latitude.toFixed(6);
                        document.getElementById('geolocation-longitude').textContent =
                            position.coords.longitude.toFixed(6);
                        document.getElementById('geolocation-accuracy').textContent =
                            Math.round(position.coords.accuracy) + ' m';
                        result.classList.remove('hidden');
                        status.textContent = 'Ubicación obtenida correctamente.';
                        button.disabled = false;
                    },
                    function (error) {
                        const messages = {
                            1: 'Permiso de ubicación denegado. Puedes habilitarlo en la configuración del navegador.',
                            2: 'El navegador no pudo determinar la ubicación del dispositivo.',
                            3: 'Se agotó el tiempo de espera al solicitar la ubicación.'
                        };

                        status.textContent =
                            messages[error.code] || 'No fue posible obtener la ubicación.';
                        button.disabled = false;
                    },
                    {
                        enableHighAccuracy: false,
                        maximumAge: 0,
                        timeout: 10000
                    }
                );
            });
        });
    </script>
</x-app-layout>
