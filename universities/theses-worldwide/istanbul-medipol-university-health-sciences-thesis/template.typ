#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let tr=meta.lang.starts-with("tr")
  let l(a,b)=if tr{a}else{b}
  let pv(k)=if named{g(k)}else{""}
  let person=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doctor=g("degree")=="doctor"
  let deg=if doctor{l([DOKTORA TEZİ],[DOCTORATE THESIS])}else{l([YÜKSEK LİSANS TEZİ],[MASTER THESIS])}
  let jury=pv("jury").split(";").map(str.trim).filter(has)
  let up(x)=if tr{upper(x.replace("i","İ").replace("ı","I"))}else{upper(x)}
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let single=1.8pt
  let footer(n)=context align(right,text(size:12pt,counter(page).display(n)))
  let margin=(left:40mm,right:25mm,y:30mm)
  set document(title:meta.title,author:if has(person){(person,)}else{()})
  set footnote(numbering:page-footnotes("1"))
  show: oni-academic-defaults
  show: oni-figures
  set page(paper:"a4",margin:margin,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:l("tr","en"),hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1cm,all:true),justify:true)
  let cover()={
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(center,{
      image("assets/medipol-logo.png",width:20mm,alt:"İstanbul Medipol Üniversitesi / Istanbul Medipol University")
      v(5mm)
      l([T.C. \ İSTANBUL MEDİPOL ÜNİVERSİTESİ \ SAĞLIK BİLİMLERİ ENSTİTÜSÜ],[T.C. \ ISTANBUL MEDIPOL UNIVERSITY \ INSTITUTE OF HEALTH SCIENCES])
      v(15mm)
      deg
      v(13mm)
      text(size:14pt,weight:"bold",up(meta.title))
      v(20mm)
      if has(person){up(person)}
      v(18mm)
      if has(g("department")){if tr{[#up(g("department")) ANABİLİM DALI]}else{[DEPARTMENT OF #up(g("department"))]}}
      v(20mm)
      if has(pv("advisor")){l([DANIŞMAN],[SUPERVISOR]);linebreak();pv("advisor")}
      if has(pv("coadvisor")){v(14mm);l([İkinci Tez Danışmanı],[Second Supervisor]);linebreak();pv("coadvisor")}
      v(1fr)
      [#l([İSTANBUL],[ISTANBUL]) #if has(g("month_year")){[– #g("month_year")]}]
      v(28mm)
    })
  }
  let substantive=has(person) or ("body","abstract","abstract-tr","abstract-en","appendix","bibliography","bib_manual","approval","declaration","dedication","preface","acknowledgements","symbols","abbreviations","ethics-decision","cv").any(k=>has(s(k))) or has(pv("approval_pdf"))
  if g("print_mode")=="print" and substantive{cover();next()}
  cover()
  if substantive{next()}
  counter(page).update(1)
  set page(numbering:"i",footer:footer("i"))
  let front(t,outlined:true)={
    show heading:set text(size:12pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:13.8pt)
    show heading.where(level:1):h=>align(center,h.body)
    heading(numbering:none,outlined:outlined,t)
  }
  if named and has(pv("approval_pdf")){
    set page(margin:0pt)
    image(pv("approval_pdf"),width:100%,alt:l("İmzalı tez onay formu","Signed thesis approval form"))
    next()
    if has(s("approval")){
      set page(margin:margin)
      front(l([TEZ ONAYI EKİ],[THESIS APPROVAL ADDENDUM]))
      s("approval")
      next()
    }
  }else if named and (has(person) or has(pv("advisor")) or has(s("approval"))){
    front(l([TEZ ONAYI FORMU],[THESIS APPROVAL FORM]))
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    grid(columns:(43mm,1fr),row-gutter:7pt,align:left,
      l([Kurum:],[Institute:]),l([İstanbul Medipol Üniversitesi Sağlık Bilimleri Enstitüsü],[Istanbul Medipol University Institute of Health Sciences]),
      l([Programın seviyesi:],[Level of Program:]),deg,
      l([Anabilim Dalı:],[Department:]),g("department"),
      l([Öğrenci:],[Student:]),person,
      l([Tez Başlığı:],[Title:]),meta.title,
      l([Sınav Yeri:],[Place:]),pv("defense_place"),
      l([Sınav Tarihi:],[Examination date:]),pv("defense_date"),
    )
    v(7mm)
    l([Tez tarafımızdan okunmuş, kapsam ve nitelik yönünden #deg olarak kabul edilmiştir.],[We have reviewed the present thesis in regard to content and quality and approved it as a #deg.])
    parbreak()
    s("approval")
    let sig(role,n)=if has(n){
      grid(columns:(36mm,1fr,29mm),column-gutter:3mm,align:(left+top,left+top,right+bottom),role,n,block(height:11mm,align(bottom,line(length:28mm))))
    }
    v(5mm)
    sig(l([Danışman İmza],[Supervisor / Signature]),pv("advisor"))
    sig(l([İkinci Danışman],[Second Supervisor]),pv("coadvisor"))
    for (i,j) in jury.enumerate(){sig(if i==0{l([Sınav Jüri Üyeleri],[Members of Examination Jury])}else{[]},j)}
    if has(pv("board_decision")){v(8mm);align(center,[#l([Enstitü Yönetim Kurulu kararı:],[Institute Board of Directors decision:]) #pv("board_decision")])}
    if has(pv("director")){v(8mm);align(center,[#pv("director") \ #l([Sağlık Bilimleri Enstitüsü Müdürü],[Director of Institute of Health Sciences])])}
    next()
  }
  if named and (has(person) or has(s("declaration"))){
    front(l([ETİK İLKE VE KURALLARA \ UYGUNLUK BEYANI],[DECLARATION OF ETHICAL COMPLIANCE]))
    l([Bu tez çalışmasının kendi çalışmam olduğunu, tezin planlanmasından yazımına kadar bütün safhalarda etik dışı davranışımın olmadığını, bu tezdeki bütün bilgileri akademik ve etik kurallar içerisinde elde ettiğimi, bu tez çalışması ile elde edilmeyen bütün bilgi ve yorumlara kaynak gösterdiğimi ve bu kaynakları da kaynaklar listesine aldığımı, yine bu tez çalışması ve yazımı sırasında patent ve telif haklarını ihlal edici bir davranışımın olmadığını beyan ederim.],[I declare that this thesis is my own work, that all information in it was obtained in accordance with academic and ethical principles, that all information obtained from other sources has been acknowledged in the references, and that no patent or copyright rights have been infringed.])
    if has(s("declaration")){parbreak();s("declaration")}
    v(18mm)
    align(right,[#person \ #l([İmza],[Signature])])
    next()
  }
  if named{
    for (t,k) in ((l([İTHAF],[DEDICATION]),"dedication"),(l([ÖNSÖZ],[PREFACE]),"preface"),(l([TEŞEKKÜR],[ACKNOWLEDGEMENTS]),"acknowledgements")){
      if has(s(k)){front(t);s(k);next()}
    }
  }
  if substantive{
    front(l([İÇİNDEKİLER],[TABLE OF CONTENTS]),outlined:false)
    show outline.entry.where(level:1):set text(weight:"bold")
    outline(title:none,depth:5,indent:6mm)
    next()
  }
  if has(s("symbols")) or has(s("abbreviations")){
    front(l([KISALTMALAR VE SİMGELER LİSTESİ],[LIST OF ABBREVIATIONS AND SYMBOLS]))
    set par(first-line-indent:0pt)
    s("symbols")
    parbreak()
    s("abbreviations")
    next()
  }
  context{
    for (t,k) in ((l([TABLOLAR LİSTESİ],[LIST OF TABLES]),table),(l([ŞEKİLLER LİSTESİ],[LIST OF FIGURES]),image)){
      if query(figure.where(kind:k)).any(f=>f.caption!=none){front(t);outline(title:none,target:figure.where(kind:k));next()}
    }
  }
  counter(page).update(1)
  set page(margin:margin,numbering:"1",footer:footer("1"))
  let tr-ab=if tr{(s("abstract"),s("abstract-tr")).filter(has).dedup().join([ ])}else{s("abstract-tr")}
  let en-ab=if tr{s("abstract-en")}else{(s("abstract"),s("abstract-en")).filter(has).dedup().join([ ])}
  let tr-keys=if tr{meta.keywords_list}else{g("keywords_tr").split(",").map(str.trim).filter(has)}
  let en-keys=if tr{meta.keywords_en_list}else{meta.keywords_list}
  let abstract(label,c,t,keys,is-tr)=if has(c) or keys.len()>0{
    if has(t){
      block(width:100%,{
        set par(justify:false,first-line-indent:0pt)
        text(weight:"bold",if is-tr{upper(t.replace("i","İ").replace("ı","I"))}else{upper(t)})
      })
      v(6pt)
    }
    front(label)
    set par(first-line-indent:0pt)
    set text(lang:if is-tr{"tr"}else{"en"})
    c
    if keys.len()>0{parbreak();v(13.8pt);[#strong(if is-tr{[Anahtar Kelimeler:]}else{[Key Words:]}) #keys.sorted().join(", ")]}
    if has(pv("funding")){parbreak();pv("funding")}
    next()
  }
  if tr{
    abstract([ÖZET],tr-ab,meta.title,tr-keys,true)
    abstract([ABSTRACT],en-ab,g("title_en"),en-keys,false)
  }else{
    abstract([ABSTRACT],en-ab,meta.title,en-keys,false)
    abstract([ÖZET],tr-ab,g("title_tr"),tr-keys,true)
  }
  counter(heading).update(0)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:single)
  show heading:set block(width:100%,sticky:true,above:lead+13.8pt,below:lead)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):h=>{
    next()
    if h.numbering!=none{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      if tr{show regex("[iı]"):t=>up(t.text);show text:upper;h}else{show text:upper;h}
    }else{h}
  }
  show heading.where(level:4).or(heading.where(level:5)):set text(style:"italic")
  show heading.where(level:6):set heading(numbering:none)
  show heading.where(level:6):set text(style:"italic")
  set figure(placement:none,numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first()),n),gap:6pt)
  show figure:set block(above:20.7pt,below:20.7pt)
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
  show figure.caption:set block(width:100%,above:6pt,below:6pt)
  show figure.caption:set align(left)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single)
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(1,counter(heading).get().first()),n))],number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  show quote.where(block:true):set block(inset:(left:2cm))
  s("body")
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    heading(numbering:none,l([KAYNAKLAR],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:6pt)}
    else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    heading(numbering:none,l([EKLER],[APPENDICES]))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      block(width:100%,sticky:true,above:13.8pt,below:lead,strong([#l([Ek],[Appendix]) #context counter(heading).display(h.numbering) #h.body]))
    }
    s("appendix")
  }
  if named{
    if has(s("ethics-decision")){next();front(l([ETİK KURUL ONAYI],[ETHICS COMMITTEE APPROVAL]));s("ethics-decision")}
    if has(s("cv")){next();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));s("cv")}
  }
}
