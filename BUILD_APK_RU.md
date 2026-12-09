# Сборка Android APK

Проект собирается через GitHub Actions на Unity 6 (6000.0.35f1), Android ARM64, IL2CPP.

## 1. Добавьте лицензию Unity

В GitHub откройте Settings → Secrets and variables → Actions → New repository secret.

Создайте секрет с именем `UNITY_LICENSE` и вставьте содержимое файла лицензии Unity в формате .ulf. Лицензию можно получить через Unity Hub / Unity Licensing. Секрет не публикуется в репозитории.

## 2. Запустите сборку

Откройте Actions → Build Android APK → Run workflow. Также сборка автоматически запускается после изменений в Assets, Packages или ProjectSettings на ветке main.

## 3. Скачайте APK

После успешного выполнения откройте завершённый workflow run и скачайте artifact `VICE-CITY-MOBILE-APK`.

## Состав первой сборки

BuildScript генерирует тестовую сцену города из примитивов, персонажа с базовым управлением и камерой от третьего лица. Это ранний тестовый билд, а не финальная игра. Для полноценной мобильной версии ещё нужно добавить touch UI, транспорт, миссии, модели, анимации, звук и оптимизацию.
