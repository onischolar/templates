#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  let kind=meta.at("article_type",default:"research")
  let gr=meta.lang_code=="el"
  let T(en,el)=if gr{el}else{en}
  let F=T("Fig.","Εικ.")
  let TB=T("Table","Πίνακας")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right+top)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:if kind in ("review","education"){"1.1."}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:15.6pt)
  show heading:set block(sticky:true,above:27.6pt,below:15.6pt)
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:7pt,below:7pt)
  set table(align:left+top)
  show table:set par(justify:false,first-line-indent:0pt,leading:15.6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt)
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[#T("Appendix","Παράρτημα") #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(name,body,numbered:false)=if has(body){heading(level:1,numbering:if numbered{"1.1."}else{none},name);body}
  let newfield(name,body)=if has(body){pagebreak(weak:true);field(name,body)}
  let authors()=if not meta.is_blind and au.len()>0{
    let af=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    for (i,a) in au.enumerate(){
      if i>0{[, ]}
      a.name
      let x=a.at("affiliation",default:"")
      if has(x){super(str(af.position(v=>v==x)+1))}
    }
    parbreak()
    for (i,x) in af.enumerate(){[#super(str(i+1)) #x];parbreak()}
  }
  let contact()=if not meta.is_blind{
    for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){
      [*#T("Correspondence","Αλληλογραφία"):* #a.name, #a.email]
      parbreak()
    }
    if has(p("contact_address")){p("contact_address");parbreak()}
  }
  let appendix()=if has(s("appendix")){
    heading(level:1,numbering:none,T("Appendices","Παραρτήματα"))
    counter(heading).update(0)
    set heading(numbering:"A.1")
    let app(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:app)
    show figure.where(kind:table):set figure(numbering:app)
    set math.equation(numbering:n=>[(#app(n))])
    show heading.where(level:1,numbering:"A.1"):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let capture(body)={
    show figure:f=>context{
      if f.kind in (image,table){
        let q=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let nr=if f.numbering==none{none}else{numbering(f.numbering,n)}
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:nr))<end-parts>])
        if f.kind==image{align(left,[#F #nr — #T("see the illustration and legend at the end.","βλ. την εικόνα και τη λεζάντα στο τέλος.")])}
        else{align(left,[#TB #nr — #T("see the table at the end.","βλ. τον πίνακα στο τέλος.")])}
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,label:none))<end-parts>#align(left,[#T("Unnumbered table — see the table at the end.","Πίνακας χωρίς αριθμό — βλ. στο τέλος.")])])
    body
  }
  align(center,strong(meta.title))
  authors()
  if meta.keywords_list.len()>0{parbreak();[*#T("Key words","Λέξεις ευρετηρίου"):* #meta.keywords_list.join(", ")]}
  parbreak()
  contact()
  if has(p("title_other")){parbreak();align(center,strong(p("title_other")))}
  if not meta.is_blind{
    for k in ("authors_other","affiliations_other","contact_other"){if has(p(k)){p(k);parbreak()}}
  }
  if has(p("keywords_other")){[#T("Λέξεις ευρετηρίου","Key words"): #p("keywords_other")];parbreak()}
  if has(p("short_title")){[*#T("Short title","Βραχύς τίτλος"):* #p("short_title")];parbreak()}
  if not meta.is_blind and has(s("funding")){[*#T("Funding","Χρηματοδότηση"):* #s("funding")]}
  let abst(other,greek)={
    let prefix=if other{"abstract-other"}else{"abstract"}
    let parts=(("objective",if greek{"ΣΚΟΠΟΣ"}else{"OBJECTIVE"}),("methods",if greek{"ΥΛΙΚΟ-ΜΕΘΟΔΟΣ"}else{"METHOD"}),("results",if greek{"ΑΠΟΤΕΛΕΣΜΑΤΑ"}else{"RESULTS"}),("conclusions",if greek{"ΣΥΜΠΕΡΑΣΜΑΤΑ"}else{"CONCLUSIONS"}))
    if has(s(prefix)){s(prefix)}
    for (suffix,name) in parts{
      let value=s(prefix+"-"+suffix)
      if has(value){parbreak();[*#name* #value]}
    }
  }
  let primary-abstract=abst(false,gr)
  let other-abstract=abst(true,not gr)
  if gr{
    if kind=="brief" and has(primary-abstract){parbreak();[Η περίληψη στην κύρια γλώσσα δεν υποβάλλεται στη βραχεία δημοσίευση. Επιλέξτε ερευνητική εργασία για να εμφανιστεί.]}
    else{newfield("Περίληψη",primary-abstract)}
  }else{newfield("Περίληψη",other-abstract)}
  if has(s("introduction")) or has(s("body")) or has(s("conclusion")){
    pagebreak(weak:true)
    if kind=="education"{outline(title:T("Contents","Περιεχόμενα"),depth:3);pagebreak(weak:true)}
    capture({field(T("Introduction","Εισαγωγή"),s("introduction"),numbered:kind in ("review","education"));s("body");field(T("Conclusions","Συμπεράσματα"),s("conclusion"),numbered:kind in ("review","education"))})
  }
  if not meta.is_blind{newfield(T("Acknowledgments","Ευχαριστίες"),s("acknowledgements"))}
  field(T("Ethics","Ηθική και δεοντολογία"),s("ethics-statement"))
  field(T("Conflict of interest","Σύγκρουση συμφερόντων"),s("conflict-of-interest"))
  field(T("AI use","Χρήση τεχνητής νοημοσύνης"),s("ai-declaration"))
  if gr{newfield("Abstract",other-abstract)}
  else{
    if kind=="brief" and has(primary-abstract){parbreak();[The primary-language abstract is not included in a short communication. Select Original research to include it.]}
    else{newfield("Abstract",primary-abstract)}
  }
  newfield(T("References","Βιβλιογραφία"),s("bibliography"))
  capture({appendix();s("tables");s("figures")})
  context{
    let items=query(<end-parts>).map(m=>m.value)
    for a in items.filter(x=>x.kind==table){
      pagebreak(weak:true)
      let cap=if a.label==none{none}else{[#TB #a.label. #if a.title!=none{a.title}]}
      show figure.where(kind:table):set block(breakable:true)
      figure(a.body,kind:table,caption:cap,numbering:none,supplement:[],outlined:false)
      if a.translated!=none{a.translated}
      if a.note!=none{a.note}
    }
    let images=items.filter(x=>x.kind==image)
    for a in images{
      pagebreak(weak:true)
      if a.label!=none{strong([#F #a.label])}
      align(center,a.body)
    }
    if images.len()>0 or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,T("Figure legends","Λεζάντες εικόνων"))
      for a in images{
        block(width:100%,above:6pt,below:6pt,[#F #a.label. #if a.title!=none{a.title}])
        if a.translated!=none{a.translated}
        if a.note!=none{a.note}
      }
      s("figure-legends")
    }
  }
}
