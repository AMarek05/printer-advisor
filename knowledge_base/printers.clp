(deftemplate user-preference
   (slot attribute (type SYMBOL))
   (slot value (type SYMBOL)))

(deftemplate recommendation
   (slot model (type SYMBOL)))

(deftemplate ui-state
   (slot kind (type SYMBOL) (allowed-symbols question conclusion))
   (slot display-key (type SYMBOL))
   (slot target-attribute (type SYMBOL) (default none))
   (multislot valid-answers (type SYMBOL)))

(defrule ask-primary-goal
   (not (user-preference (attribute primary-goal)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-primary-goal)
                     (target-attribute primary-goal)
                     (valid-answers ultra-high-print-quality
                                    moddability
                                    ease-of-use
                                    big-build-volume
                                    portability))))

(defrule ask-affordability
   (user-preference (attribute primary-goal)
                    (value ultra-high-print-quality | moddability | ease-of-use | big-build-volume))
   (not (user-preference (attribute affordability)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-affordability)
                     (target-attribute affordability)
                     (valid-answers yes no))))

(defrule recommend-ultimaker-2
   (user-preference (attribute primary-goal) (value ultra-high-print-quality))
   (user-preference (attribute affordability) (value no))
   =>
   (assert (recommendation (model ultimaker-2)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-dual-extrusion
   (user-preference (attribute primary-goal) (value ultra-high-print-quality))
   (user-preference (attribute affordability) (value yes))
   (not (user-preference (attribute dual-extrusion)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-dual-extrusion)
                     (target-attribute dual-extrusion)
                     (valid-answers yes no))))

(defrule recommend-deezmaker-bukobot-v2-duo
   (user-preference (attribute primary-goal) (value ultra-high-print-quality))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute dual-extrusion) (value yes))
   =>
   (assert (recommendation (model deezmaker-bukobot-v2-duo)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule recommend-deezmaker-bukobot-v2
   (user-preference (attribute primary-goal) (value ultra-high-print-quality))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute dual-extrusion) (value no))
   =>
   (assert (recommendation (model deezmaker-bukobot-v2)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-assembly-type-for-moddability
   (user-preference (attribute primary-goal) (value moddability))
   (user-preference (attribute affordability) (value yes | no))
   (not (user-preference (attribute assembly-type)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-assembly-type)
                     (target-attribute assembly-type)
                     (valid-answers kit assembled))))

(defrule recommend-robo3d
   (user-preference (attribute primary-goal) (value moddability))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute assembly-type) (value assembled))
   =>
   (assert (recommendation (model robo3d)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule recommend-lulzbot-kittaz
   (user-preference (attribute primary-goal) (value moddability))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute assembly-type) (value kit))
   =>
   (assert (recommendation (model lulzbot-kittaz)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule recommend-lulzbot-taz-4
   (user-preference (attribute primary-goal) (value moddability))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute assembly-type) (value assembled))
   =>
   (assert (recommendation (model lulzbot-taz-4)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-volume-or-speed
   (user-preference (attribute primary-goal) (value moddability))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute assembly-type) (value kit))
   (not (user-preference (attribute volume-or-speed)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-volume-or-speed)
                     (target-attribute volume-or-speed)
                     (valid-answers speed build-volume))))

(defrule recommend-velleman-k8200
   (user-preference (attribute primary-goal) (value moddability))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute assembly-type) (value kit))
   (user-preference (attribute volume-or-speed) (value speed))
   =>
   (assert (recommendation (model velleman-k8200)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-extra-build-volume
   (user-preference (attribute primary-goal) (value moddability))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute assembly-type) (value kit))
   (user-preference (attribute volume-or-speed) (value build-volume))
   (not (user-preference (attribute extra-build-volume)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-extra-build-volume)
                     (target-attribute extra-build-volume)
                     (valid-answers a-little-more a-lot-more))))

(defrule recommend-rigidbot-big-from-moddability
   (user-preference (attribute primary-goal) (value moddability))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute assembly-type) (value kit))
   (user-preference (attribute volume-or-speed) (value build-volume))
   (user-preference (attribute extra-build-volume) (value a-lot-more))
   =>
   (assert (recommendation (model rigidbot-big)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-support-preference
   (user-preference (attribute primary-goal) (value moddability))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute assembly-type) (value kit))
   (user-preference (attribute volume-or-speed) (value build-volume))
   (user-preference (attribute extra-build-volume) (value a-little-more))
   (not (user-preference (attribute support-preference)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-support-preference)
                     (target-attribute support-preference)
                     (valid-answers community company))))

(defrule recommend-rigidbot-regular
   (user-preference (attribute primary-goal) (value moddability))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute assembly-type) (value kit))
   (user-preference (attribute volume-or-speed) (value build-volume))
   (user-preference (attribute extra-build-volume) (value a-little-more))
   (user-preference (attribute support-preference) (value community))
   =>
   (assert (recommendation (model rigidbot-regular)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule recommend-printrbot-metal-plus
   (user-preference (attribute primary-goal) (value moddability))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute assembly-type) (value kit))
   (user-preference (attribute volume-or-speed) (value build-volume))
   (user-preference (attribute extra-build-volume) (value a-little-more))
   (user-preference (attribute support-preference) (value company))
   =>
   (assert (recommendation (model printrbot-metal-plus)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-ease-or-volume
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (not (user-preference (attribute ease-or-volume)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-ease-or-volume)
                     (target-attribute ease-or-volume)
                     (valid-answers ease-of-use build-volume))))

(defrule recommend-dremel-ideabuilder
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute ease-or-volume) (value ease-of-use))
   =>
   (assert (recommendation (model dremel-ideabuilder)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-open-source
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute ease-or-volume) (value build-volume))
   (not (user-preference (attribute open-source)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-open-source)
                     (target-attribute open-source)
                     (valid-answers yes no-or-dont-care))))

(defrule ask-dual-extruder-for-affordable-ease-of-use
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute ease-or-volume) (value build-volume))
   (user-preference (attribute open-source) (value yes | no-or-dont-care))
   (not (user-preference (attribute dual-extruder)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-dual-extruder)
                     (target-attribute dual-extruder)
                     (valid-answers yes no))))

(defrule recommend-solidoodle-4
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute ease-or-volume) (value build-volume))
   (user-preference (attribute open-source) (value yes))
   (user-preference (attribute dual-extruder) (value no))
   =>
   (assert (recommendation (model solidoodle-4)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-big-build-volume-for-open-source
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute ease-or-volume) (value build-volume))
   (user-preference (attribute open-source) (value yes))
   (user-preference (attribute dual-extruder) (value yes))
   (not (user-preference (attribute big-build-volume)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-big-build-volume)
                     (target-attribute big-build-volume)
                     (valid-answers yes no))))

(defrule recommend-solidoodle-workbench
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute ease-or-volume) (value build-volume))
   (user-preference (attribute open-source) (value yes))
   (user-preference (attribute dual-extruder) (value yes))
   (user-preference (attribute big-build-volume) (value yes))
   =>
   (assert (recommendation (model solidoodle-workbench)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule recommend-solidoodle-workbench-apprentice
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute ease-or-volume) (value build-volume))
   (user-preference (attribute open-source) (value yes))
   (user-preference (attribute dual-extruder) (value yes))
   (user-preference (attribute big-build-volume) (value no))
   =>
   (assert (recommendation (model solidoodle-workbench-apprentice)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule recommend-xyzprinting-davinci-2-0
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute ease-or-volume) (value build-volume))
   (user-preference (attribute open-source) (value no-or-dont-care))
   (user-preference (attribute dual-extruder) (value yes))
   =>
   (assert (recommendation (model xyzprinting-davinci-2-0)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-built-in-scanner
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute ease-or-volume) (value build-volume))
   (user-preference (attribute open-source) (value no-or-dont-care))
   (user-preference (attribute dual-extruder) (value no))
   (not (user-preference (attribute built-in-scanner)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-built-in-scanner)
                     (target-attribute built-in-scanner)
                     (valid-answers cool eh))))

(defrule recommend-xyzprinting-davinci-1-0-aio
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute ease-or-volume) (value build-volume))
   (user-preference (attribute open-source) (value no-or-dont-care))
   (user-preference (attribute dual-extruder) (value no))
   (user-preference (attribute built-in-scanner) (value cool))
   =>
   (assert (recommendation (model xyzprinting-davinci-1-0-aio)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule recommend-xyzprinting-davinci-1-0
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute ease-or-volume) (value build-volume))
   (user-preference (attribute open-source) (value no-or-dont-care))
   (user-preference (attribute dual-extruder) (value no))
   (user-preference (attribute built-in-scanner) (value eh))
   =>
   (assert (recommendation (model xyzprinting-davinci-1-0)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-opposed-to-makerbot-for-ease-of-use
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value no))
   (not (user-preference (attribute opposed-to-makerbot)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-opposed-to-makerbot)
                     (target-attribute opposed-to-makerbot)
                     (valid-answers yes no))))

(defrule recommend-makerbot-replicator-2
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value no))
   =>
   (assert (recommendation (model makerbot-replicator-2)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-makerbot-clone
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (not (user-preference (attribute makerbot-clone)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-makerbot-clone)
                     (target-attribute makerbot-clone)
                     (valid-answers thats-fine no-way))))

(defrule recommend-flashforge-creator
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute makerbot-clone) (value thats-fine))
   =>
   (assert (recommendation (model flashforge-creator)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-dual-extruder-for-premium-ease-of-use
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute makerbot-clone) (value no-way))
   (not (user-preference (attribute dual-extruder)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-dual-extruder)
                     (target-attribute dual-extruder)
                     (valid-answers yes no))))

(defrule recommend-single-extruder-premium-trio
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute makerbot-clone) (value no-way))
   (user-preference (attribute dual-extruder) (value no))
   =>
   (assert (recommendation (model seemecnc-orion-delta)))
   (assert (recommendation (model airwolf-hdx)))
   (assert (recommendation (model leapfrog-creatr)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-multiple-build-volume-price))))

(defrule ask-triple-extruder
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute makerbot-clone) (value no-way))
   (user-preference (attribute dual-extruder) (value yes))
   (not (user-preference (attribute triple-extruder)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-triple-extruder)
                     (target-attribute triple-extruder)
                     (valid-answers cool eh))))

(defrule recommend-3d-systems-cubepro-trio
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute makerbot-clone) (value no-way))
   (user-preference (attribute dual-extruder) (value yes))
   (user-preference (attribute triple-extruder) (value cool))
   =>
   (assert (recommendation (model 3d-systems-cubepro-trio)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-big-build-volume-for-dual-extruder
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute makerbot-clone) (value no-way))
   (user-preference (attribute dual-extruder) (value yes))
   (user-preference (attribute triple-extruder) (value eh))
   (not (user-preference (attribute big-build-volume)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-dual-extruder-big-build-volume)
                     (target-attribute big-build-volume)
                     (valid-answers yes no))))

(defrule recommend-leapfrog-creatr-xl-from-ease-of-use
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute makerbot-clone) (value no-way))
   (user-preference (attribute dual-extruder) (value yes))
   (user-preference (attribute triple-extruder) (value eh))
   (user-preference (attribute big-build-volume) (value yes))
   =>
   (assert (recommendation (model leapfrog-creatr-xl)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule recommend-leapfrog-creatr-hs
   (user-preference (attribute primary-goal) (value ease-of-use))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute makerbot-clone) (value no-way))
   (user-preference (attribute dual-extruder) (value yes))
   (user-preference (attribute triple-extruder) (value eh))
   (user-preference (attribute big-build-volume) (value no))
   =>
   (assert (recommendation (model leapfrog-creatr-hs)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-build-volume-tier
   (user-preference (attribute primary-goal) (value big-build-volume))
   (user-preference (attribute affordability) (value yes))
   (not (user-preference (attribute build-volume-tier)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-build-volume-tier)
                     (target-attribute build-volume-tier)
                     (valid-answers big really-big))))

(defrule recommend-rigidbot-big-from-volume
   (user-preference (attribute primary-goal) (value big-build-volume))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute build-volume-tier) (value big))
   =>
   (assert (recommendation (model rigidbot-big)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-assembly-type-for-really-big-volume
   (user-preference (attribute primary-goal) (value big-build-volume))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute build-volume-tier) (value really-big))
   (not (user-preference (attribute assembly-type)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-assembly-type)
                     (target-attribute assembly-type)
                     (valid-answers assembled kit))))

(defrule recommend-wanhao-duplicator-5
   (user-preference (attribute primary-goal) (value big-build-volume))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute build-volume-tier) (value really-big))
   (user-preference (attribute assembly-type) (value assembled))
   =>
   (assert (recommendation (model wanhao-duplicator-5)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule recommend-seemecnc-rostock-max-v2
   (user-preference (attribute primary-goal) (value big-build-volume))
   (user-preference (attribute affordability) (value yes))
   (user-preference (attribute build-volume-tier) (value really-big))
   (user-preference (attribute assembly-type) (value kit))
   =>
   (assert (recommendation (model seemecnc-rostock-max-v2)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-opposed-to-makerbot-for-big-volume
   (user-preference (attribute primary-goal) (value big-build-volume))
   (user-preference (attribute affordability) (value no))
   (not (user-preference (attribute opposed-to-makerbot)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-opposed-to-makerbot)
                     (target-attribute opposed-to-makerbot)
                     (valid-answers yes no))))

(defrule recommend-makerbot-replicator-z18
   (user-preference (attribute primary-goal) (value big-build-volume))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value no))
   =>
   (assert (recommendation (model makerbot-replicator-z18)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule recommend-leapfrog-creatr-xl-from-big-volume
   (user-preference (attribute primary-goal) (value big-build-volume))
   (user-preference (attribute affordability) (value no))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   =>
   (assert (recommendation (model leapfrog-creatr-xl)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-opposed-to-makerbot-for-portability
   (user-preference (attribute primary-goal) (value portability))
   (not (user-preference (attribute opposed-to-makerbot)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-opposed-to-makerbot)
                     (target-attribute opposed-to-makerbot)
                     (valid-answers yes no))))

(defrule recommend-makerbot-replicator-mini
   (user-preference (attribute primary-goal) (value portability))
   (user-preference (attribute opposed-to-makerbot) (value no))
   =>
   (assert (recommendation (model makerbot-replicator-mini)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-portability-level
   (user-preference (attribute primary-goal) (value portability))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (not (user-preference (attribute portability-level)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-portability-level)
                     (target-attribute portability-level)
                     (valid-answers foldable-and-battery-operable lightweight-and-small))))

(defrule recommend-portabee-go
   (user-preference (attribute primary-goal) (value portability))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute portability-level) (value foldable-and-battery-operable))
   =>
   (assert (recommendation (model portabee-go)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule ask-materials-or-portability
   (user-preference (attribute primary-goal) (value portability))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute portability-level) (value lightweight-and-small))
   (not (user-preference (attribute materials-or-portability)))
   =>
   (assert (ui-state (kind question)
                     (display-key ask-materials-or-portability)
                     (target-attribute materials-or-portability)
                     (valid-answers more-materials portability))))

(defrule recommend-deezmaker-bukito
   (user-preference (attribute primary-goal) (value portability))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute portability-level) (value lightweight-and-small))
   (user-preference (attribute materials-or-portability) (value more-materials))
   =>
   (assert (recommendation (model deezmaker-bukito)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))

(defrule recommend-printrbot-simple-metal
   (user-preference (attribute primary-goal) (value portability))
   (user-preference (attribute opposed-to-makerbot) (value yes))
   (user-preference (attribute portability-level) (value lightweight-and-small))
   (user-preference (attribute materials-or-portability) (value portability))
   =>
   (assert (recommendation (model printrbot-simple-metal)))
   (assert (ui-state (kind conclusion)
                     (display-key conclusion-single))))
