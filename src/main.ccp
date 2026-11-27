#include <Geode/Geode.hpp>
#include <Geode/modify/LevelInfoLayer.hpp>

using namespace geode::prelude;

class $modify(InfectionLevelInfoLayer, LevelInfoLayer) {
    struct Fields {
        int m_taps = 0;
    };

    bool init(GJGameLevel* level, bool challenge) {
        if (!LevelInfoLayer::init(level, challenge)) return false;

        // Stereo Madness has level ID 1
        if (level && level->m_levelID == 1 && this->m_difficultySprite) {
            auto hitArea = CCSprite::create();
            hitArea->setContentSize(this->m_difficultySprite->getContentSize() * 1.25f);
            hitArea->setOpacity(0);

            auto btn = CCMenuItemSpriteExtra::create(
                hitArea,
                this,
                menu_selector(InfectionLevelInfoLayer::onSecretFace)
            );

            auto menu = CCMenu::create();
            menu->setPosition({0, 0});
            btn->setPosition(this->m_difficultySprite->getPosition());
            menu->addChild(btn);
            this->addChild(menu, 15);
        }

        return true;
    }

    void onSecretFace(CCObject*) {
        m_fields->m_taps++;
        if (m_fields->m_taps >= 3) {
            m_fields->m_taps = 0;
            int phase = Mod::get()->getSavedValue<int>("infection_phase", 0);
            phase++;
            Mod::get()->setSavedValue("infection_phase", phase);

            FLAlertLayer::create(
                "Infection",
                fmt::format("Infection phase updated to {}", phase).c_str(),
                "OK"
            )->show();
        }
    }
};
