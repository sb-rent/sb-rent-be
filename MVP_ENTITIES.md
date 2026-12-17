# SB-Rent MVP - JPA Entity Documentation

## Обзор MVP сущностей

Создан минимальный набор JPA Entity для MVP версии системы аренды недвижимости, включающий только базовые таблицы:

- **PropertyType** - типы недвижимости
- **Property** - основная сущность недвижимости  
- **Media** - медиафайлы (фото, видео)
- **PhotoAlbum** - альбомы фотографий

## Entity структура

### 1. PropertyType
`src/main/java/com/sbrent/entity/PropertyType.java`

**Назначение**: Справочник типов недвижимости (квартира, дом, вилла, студия и т.д.)

**Основные поля**:
- `id` - UUID первичный ключ
- `code` - уникальный код (APARTMENT, HOUSE, VILLA)
- `name` - человекочитаемое название
- `description` - описание типа
- `icon` - иконка для UI
- `sortOrder` - порядок сортировки
- `isActive` - активен ли тип

**Отношения**:
- `@OneToMany` → Property (один тип может иметь много объектов)

### 2. Property  
`src/main/java/com/sbrent/entity/Property.java`

**Назначение**: Основная сущность объекта недвижимости для аренды

**Основные поля**:
- `id` - UUID первичный ключ
- `title` - заголовок объявления
- `shortDescription` / `fullDescription` - описания
- `status` - статус (ACTIVE, INACTIVE, DRAFT, ARCHIVED)
- `areaM2` - площадь в кв.м
- `roomsCount` / `bathroomsCount` - количество комнат/ванных
- `maxGuests` - максимум гостей
- `basePriceCents` - базовая цена за сутки в центах
- `currency` - валюта (по умолчанию USD)
- `slug` - SEO-friendly URL

**Отношения**:
- `@ManyToOne` → PropertyType (много объектов к одному типу)
- `@OneToMany` → Media (один объект может иметь много медиафайлов)
- `@OneToMany` → PhotoAlbum (один объект может иметь много альбомов)

**Enum**:
```java
public enum PropertyStatus {
    ACTIVE, INACTIVE, DRAFT, ARCHIVED
}
```

### 3. Media
`src/main/java/com/sbrent/entity/Media.java`

**Назначение**: Медиафайлы объектов (фото, видео, планы)

**Основные поля**:
- `id` - UUID первичный ключ
- `mediaType` - тип медиа (PHOTO, VIDEO, PHOTO_360, FLOOR_PLAN)
- `url` - ссылка на файл
- `fileName` - имя файла
- `fileSizeBytes` - размер файла
- `width` / `height` - размеры изображения
- `durationSeconds` - длительность видео
- `sortOrder` - порядок отображения
- `isCover` - обложка объекта
- `altText` - альтернативный текст

**Отношения**:
- `@ManyToOne` → Property (много файлов к одному объекту)
- `@ManyToOne` → PhotoAlbum (может принадлежать альбому)

**Enum**:
```java
public enum MediaType {
    PHOTO, VIDEO, PHOTO_360, FLOOR_PLAN
}
```

### 4. PhotoAlbum
`src/main/java/com/sbrent/entity/PhotoAlbum.java`

**Назначение**: Организация фотографий в альбомы (Интерьер, Экстерьер, Удобства)

**Основные поля**:
- `id` - UUID первичный ключ
- `name` - название альбома
- `description` - описание
- `sortOrder` - порядок отображения
- `isActive` - активен ли альбом

**Отношения**:
- `@ManyToOne` → Property (много альбомов к одному объекту)
- `@OneToMany` → Media (один альбом может содержать много медиафайлов)

## Repository классы

Созданы базовые Repository интерфейсы для каждой Entity:

### PropertyRepository
- `findByStatus()` - поиск по статусу
- `findBySlug()` - поиск по slug
- `findActivePropertiesWithDetails()` - активные с загрузкой деталей
- `findByPriceRange()` - поиск по ценовому диапазону

### PropertyTypeRepository
- `findByCode()` - поиск по коду
- `findByIsActiveTrueOrderBySortOrder()` - активные типы по порядку
- `findByNameIgnoreCase()` - поиск по имени

### MediaRepository
- `findByPropertyIdOrderBySortOrder()` - медиа объекта по порядку
- `findByPropertyIdAndIsCoverTrue()` - обложка объекта
- `findByPropertyIdAndMediaTypeOrderBySortOrder()` - по типу медиа
- `findByAlbumIdOrderBySortOrder()` - медиа альбома

### PhotoAlbumRepository
- `findByPropertyIdOrderBySortOrder()` - альбомы объекта
- `findByPropertyIdAndIsActiveTrueOrderBySortOrder()` - активные альбомы
- `findByPropertyIdAndName()` - поиск по названию

## Конфигурация

### Application класс
```java
@SpringBootApplication
@EntityScan(basePackages = "com.sbrent.entity")
@EnableJpaRepositories(basePackages = "com.sbrent.repository")
public class SbRentBeApplication
```

### База данных
- **Схема**: `VOKH_DEV`
- **Все таблицы созданы**: через Flyway миграции
- **Справочные данные загружены**: 20 типов недвижимости доступны

## Тестирование

✅ **Компиляция**: Все Entity успешно компилируются  
✅ **Spring Data JPA**: Найдено 4 JPA repository интерфейса  
✅ **Hibernate**: Entity корректно инициализированы  
✅ **База данных**: Подключение к PostgreSQL установлено  
✅ **Миграции**: Схема актуальна (version 005)

## Следующие шаги

1. **API слой**: Создание REST контроллеров (не включено в MVP)
2. **Валидация**: Добавление Bean Validation аннотаций
3. **DTO**: Создание Data Transfer Objects для API
4. **Сервисный слой**: Бизнес-логика (не включено в MVP)
5. **Безопасность**: Spring Security интеграция
6. **Тесты**: Unit и Integration тесты

## Примеры использования

### Базовые операции с Property

```java
// Внедрение репозитория
@Autowired
private PropertyRepository propertyRepository;
@Autowired
private PropertyTypeRepository propertyTypeRepository;

// Создание нового объекта недвижимости
PropertyType apartment = propertyTypeRepository.findByCode("APARTMENT").get();

Property property = Property.builder()
    .title("Уютная квартира в центре")
    .shortDescription("2-комнатная квартира рядом с метро")
    .propertyType(apartment)
    .roomsCount(2)
    .bathroomsCount(1)
    .maxGuests(4)
    .basePriceCents(5000_00L) // $50.00 за сутки
    .status(Property.PropertyStatus.DRAFT)
    .build();

propertyRepository.save(property);

// Поиск активных объектов
List<Property> activeProperties = propertyRepository.findByStatus(Property.PropertyStatus.ACTIVE);

// Поиск по ценовому диапазону ($30-100 за сутки)
List<Property> affordableProperties = propertyRepository.findByPriceRange(
    3000_00L, 10000_00L, Property.PropertyStatus.ACTIVE
);
```

Система готова для дальнейшей разработки MVP функциональности!