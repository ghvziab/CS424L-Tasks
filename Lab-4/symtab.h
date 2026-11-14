#include <string>
#include <map>
using namespace std;

struct sym_ent {
    string type;
};

class sym_tab {
public:
    map<string, sym_ent*> table;
    sym_tab* prev;

    sym_tab(sym_tab* p) {
        prev = p;
    }

    bool put(string name, sym_ent* s) {
        if (table.count(name) == 0) {
            table[name] = s;
            return true;
        }
        return false;
    }

    sym_ent* get(string name) {
        // search from the current scope
        for (sym_tab* i = this; i != NULL; i = i->prev) {
            if (i->table.count(name) > 0)
                return i->table[name];
        }
        return NULL;
    }

    ~sym_tab() {
        for (map<string, sym_ent*>::iterator i = table.begin();
             i != table.end(); i++) {
            delete i->second;
        }
    }
};
