#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let pair(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let tr=meta.lang.starts-with("tr")
  let l(a,b)=if tr{a}else{b}
  let named=not meta.is_blind
  let pv(k)=if named{g(k)}else{""}
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree=g("degree",d:"master")
  let dt=(master:"YÜKSEK LİSANS TEZİ",doctor:"DOKTORA TEZİ",art:"SANATTA YETERLİK TEZİ").at(degree)
  let de=(master:"M.S. Thesis",doctor:"Ph.D. Thesis",art:"Proficiency in Art Thesis").at(degree)
  let mode=g("print_mode",d:"electronic")
  let paper=mode!="electronic"
  let duplex=mode=="bound-duplex"
  let lead=8.7pt
  let single=1.8pt
  let new()=pagebreak(weak:true)
  let fresh()=if duplex{pagebreak(to:"odd",weak:true)}else{new()}
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let dep=g("department")
  let dept-title=if not has(dep){""}else if up(dep).ends-with("ANA BİLİM DALI") or up(dep).ends-with("ANABİLİM DALI"){dep}else{dep+" Ana Bilim Dalı"}
  let prog=g("program")
  let program-title=if not has(prog){""}else if up(prog).ends-with("BİLİM DALI"){prog}else{prog+" Bilim Dalı"}
  let tt=if tr{meta.title}else{g("title_tr")}
  let te=if tr{g("title_en")}else{meta.title}
  let has-body=has(a) or ("body","copyright","ethics","approval","dedication","acknowledgements","abstract","abstract-tr","abstract-en","symbols","abbreviations","bibliography","bib_manual","appendix","cv","vita").any(k=>has(s(k)))
  let turk=if tr{pair(s("abstract"),s("abstract-tr"))}else{s("abstract-tr")}
  let english=if tr{s("abstract-en")}else{pair(s("abstract"),s("abstract-en"))}
  let kt=if tr{meta.keywords_list}else{g("keywords_tr").split(",").map(str.trim).filter(has)}
  let ke=if tr{meta.keywords_en_list}else{meta.keywords_list}
  let footer(n)=context align(center,text(size:12pt,counter(page).display(n)))
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  set footnote(numbering:page-footnotes("1"))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:(x:27.5mm,top:30mm,bottom:20mm),numbering:none,footer-descent:5mm)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:l("tr","en"),hyphenate:false)
  set par(first-line-indent:0pt,leading:lead,spacing:14.7pt,justify:true)
  let front(title,listed:true)={
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:41.4pt)
    show heading.where(level:1):h=>align(center,h.body)
    heading(numbering:none,outlined:listed,title)
  }
  if paper and has-body{
    v(1pt)
    pagebreak()
    align(center+horizon,image("assets/emblem.jpg",width:90mm,alt:"Gazi Üniversitesi"))
    new()
  }
  align(center,{
    set par(justify:false,leading:single,spacing:single)
    set text(size:14pt,weight:"bold")
    v(12mm)
    if tr{up(meta.title)}else{upper(meta.title)}
    v(1fr)
    if has(a){a}
    v(1fr)
    dt
    if has(dept-title){parbreak();up(dept-title)}
    if has(program-title){parbreak();up(program-title)}
    v(1fr)
    [GAZİ ÜNİVERSİTESİ \ EĞİTİM BİLİMLERİ ENSTİTÜSÜ]
    v(1fr)
    if has(g("month_year")){up(g("month_year"))}else{g("year")}
  })
  if not has-body{return}
  new()
  counter(page).update(1)
  set page(numbering:"i",footer:footer("i"))
  if named and (has(a) or has(s("copyright"))){
    front([TELİF HAKKI VE TEZ FOTOKOPİ İZİN FORMU])
    [Bu tezin tüm hakları saklıdır. Kaynak göstermek koşuluyla tezin teslim tarihinden itibaren #if has(pv("embargo_months")){pv("embargo_months")}else{[……]} ay sonra tezden fotokopi çekilebilir.]
    if has(s("copyright")){parbreak();s("copyright")}
    v(23mm)
    strong[YAZARIN]
    parbreak()
    let parts=a.split(" ")
    let forename=if parts.len()>1{parts.slice(0,-1).join(" ")}else{a}
    let surname=if parts.len()>1{parts.last()}else{""}
    grid(columns:(38mm,1fr),row-gutter:7pt,align:left,[Adı:],forename,[SOYADI:],surname,[Bölümü:],g("department"),[İmza:],block(height:13mm),[Teslim Tarihi:],pv("deposit_date"))
    v(18mm)
    strong[TEZİN]
    parbreak()
    grid(columns:(38mm,1fr),row-gutter:7pt,align:left,[Türkçe Adı:],tt,[İngilizce Adı:],te)
    new()
  }
  if named and (has(a) or has(s("ethics"))){
    front([ETİK İLKELERE UYGUNLUK BEYANI])
    [Tez yazma sürecinde bilimsel ve etik ilkelere uyduğumu, yararlandığım tüm kaynakları kaynak gösterme ilkelerine uygun olarak kaynakçada belirttiğimi ve bu bölümler dışındaki tüm ifadelerin şahsıma ait olduğunu beyan ederim.]
    if has(s("ethics")){parbreak();s("ethics")}
    v(22mm)
    align(right,[Yazar Adı SOYADI: #a \ İmza:])
    new()
  }
  if named and (has(a) or has(s("approval")) or has(pv("advisor"))){
    {
      show heading:set text(weight:"bold",size:14pt)
      show heading:set block(width:100%,sticky:true,above:0pt,below:20.7pt)
      show heading.where(level:1):h=>align(center,h.body)
      heading(numbering:none,[JÜRİ ONAY SAYFASI])
    }
    let vote=pv("decision")
    [#a tarafından hazırlanan “#meta.title” adlı tez çalışması aşağıdaki jüri tarafından #if vote=="unanimous"{[oy birliği ile]}else if vote=="majority"{[oy çokluğu ile]} Gazi Üniversitesi #if has(dept-title){[#dept-title’nda]} #dt olarak kabul edilmiştir.]
    if has(s("approval")){parbreak();s("approval")}
    let jury=pv("jury").split(";").map(str.trim).filter(has)
    let sig(role,n,unit:"")=if has(n){
      set par(justify:false,first-line-indent:0pt,leading:single)
      v(2mm)
      grid(columns:(1fr,42mm),align:(left+top,right+bottom),column-gutter:4mm,[#role #n #if has(unit){linebreak();[(#unit)]}],block(height:12mm,align(bottom,line(length:40mm))))
    }
    sig([Danışman:],pv("advisor"),unit:pv("advisor_affiliation"))
    sig([İkinci Danışman:],pv("coadvisor"),unit:pv("coadvisor_affiliation"))
    for (i,j) in jury.enumerate(){sig(if i==0{[Başkan:]}else{[Üye:]},j)}
    if has(pv("defense_date")){v(3mm);[Tez Savunma Tarihi: #pv("defense_date")]}
    v(4mm)
    [Bu tezin #if has(dept-title){[#dept-title’nda]} #dt olması için şartları yerine getirdiğini onaylıyorum.]
    v(5mm)
    align(right,[#pv("director") \ Eğitim Bilimleri Enstitüsü Müdürü])
    new()
  }
  if named and has(s("dedication")){align(right+horizon,emph(s("dedication")));new()}
  if named and has(s("acknowledgements")){front(l([TEŞEKKÜR],[ACKNOWLEDGEMENTS]));s("acknowledgements");new()}
  let summary(c,title,keys,is-tr)={
    set text(lang:if is-tr{"tr"}else{"en"})
    align(center,{
      set text(weight:"bold",size:12pt)
      set par(justify:false,spacing:single,leading:single)
      if has(title){if is-tr{up(title)}else{upper(title)};parbreak()}
      if is-tr{[(#dt)]}else{[(#de)]}
      v(13.8pt)
      if has(a){a;parbreak()}
      if is-tr{[GAZİ ÜNİVERSİTESİ \ EĞİTİM BİLİMLERİ ENSTİTÜSÜ]}else{[GAZI UNIVERSITY \ GRADUATE SCHOOL OF EDUCATIONAL SCIENCES]}
      parbreak()
      if is-tr{g("month_year")}else{g("month_year_en")}
    })
    v(20.7pt)
    front(if is-tr{[ÖZ]}else{[ABSTRACT]})
    set par(leading:single,spacing:single,first-line-indent:0pt)
    c
    v(20.7pt)
    if keys.len()>0{[#strong(if is-tr{[Anahtar Kelimeler:]}else{[Keywords:]}) #keys.join(", ")];parbreak()}
    if has(g("pages")){[#strong(if is-tr{[Sayfa Adedi:]}else{[Page Number:]}) #g("pages")];parbreak()}
    if has(pv("advisor")){[#strong(if is-tr{[Danışman:]}else{[Supervisor:]}) #pv("advisor")];parbreak()}
    if has(pv("coadvisor")){[#strong(if is-tr{[İkinci Danışman:]}else{[Second Supervisor:]}) #pv("coadvisor")]}
  }
  if has(turk) or kt.len()>0{summary(turk,tt,kt,true);new()}
  if has(english) or ke.len()>0{summary(english,te,ke,false);new()}
  front(l([İÇİNDEKİLER],[TABLE OF CONTENTS]),listed:false)
  set par(leading:single,spacing:5pt)
  show outline.entry.where(level:1):set text(weight:"bold")
  show outline.entry:e=>context{
    if e.element.func()==heading and e.element.level==1 and e.element.numbering=="I"{
      block(width:100%,above:10pt,below:4pt,{
        link(e.element.location(),[#l([BÖLÜM],[CHAPTER]) #numbering("I",counter(heading).at(e.element.location()).first())])
        parbreak()
        link(e.element.location(),e.indented([], [#if tr{show regex("[iı]"):x=>up(x.text);show text:upper;e.element.body}else{show text:upper;e.element.body} #box(width:1fr,repeat([.])) #e.page()]))
      })
    }else{e}
  }
  outline(title:none,depth:5,indent:9mm)
  new()
  context{
    for (t,k) in ((l([TABLOLAR LİSTESİ],[LIST OF TABLES]),table),(l([ŞEKİLLER LİSTESİ],[LIST OF FIGURES]),image)){
      if query(figure.where(kind:k)).any(f=>f.caption!=none){
        front(t)
        show outline.entry:e=>link(e.element.location(),e.indented([],{
          set text(weight:"regular")
          [#e.prefix()#if k==image{[.]} #e.element.caption.body #box(width:1fr,e.fill) #e.page()]
        }))
        outline(title:none,target:figure.where(kind:k))
        new()
      }
    }
  }
  if has(s("symbols")) or has(s("abbreviations")){front(l([SİMGELER VE KISALTMALAR LİSTESİ],[SYMBOLS AND ABBREVIATIONS]));s("symbols");parbreak();s("abbreviations");new()}
  fresh()
  counter(page).update(1)
  set page(numbering:"1",footer:footer("1"))
  set text(size:12pt)
  set par(leading:lead,spacing:14.7pt,justify:true)
  counter(heading).update(0)
  set heading(numbering:"I")
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:lead)
  show heading:set par(leading:single,first-line-indent:0pt)
  show heading.where(level:1):h=>{
    fresh()
    v(62.1pt)
    align(center,strong(context [#l([BÖLÜM],[CHAPTER]) #counter(heading).display("I")]))
    v(20.7pt)
    align(center,text(weight:"bold",size:14pt,if tr{show regex("[iı]"):x=>up(x.text);show text:upper;h.body}else{show text:upper;h.body}))
    v(41.4pt)
  }
  show heading.where(level:2):set heading(numbering:none)
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading.where(level:2):set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(weight:"bold",size:12pt)
  show heading.where(level:4):set text(weight:"bold",style:"italic",size:12pt)
  show heading.where(level:5).or(heading.where(level:6)):set text(weight:"regular",style:"italic",size:12pt)
  show heading.where(level:3):set block(inset:(left:12.5mm))
  show heading.where(level:4):set block(inset:(left:25mm))
  show heading.where(level:5):set block(inset:(left:37.5mm))
  show heading.where(level:6):set block(inset:(left:50mm))
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure:set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.caption.where(kind:table):c=>context block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    strong([#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}])
    linebreak();emph(c.body)
  })
  show figure.caption.where(kind:image):c=>context block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    strong([#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}])
    linebreak();emph(c.body)
  })
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single)
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(leading:1.5pt,spacing:1.5pt)
  s("body")
  if has(s("bibliography")) or has(s("bib_manual")){
    fresh()
    front(l([KAYNAKLAR],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    new();front(l([EKLER],[APPENDICES]))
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
  if named and (has(s("cv")) or has(s("vita"))){new();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));pair(s("cv"),s("vita"))}
  if paper{
    new()
    set page(numbering:none,footer:none)
    align(center+horizon,{
      image("assets/rectorate.jpg",width:160mm,alt:"Gazi Üniversitesi rektörlük binası")
      v(12mm)
      text(font:("Monotype Corsiva",)+latin-serif,size:20pt,weight:"bold",[GAZİLİ OLMAK AYRICALIKTIR…])
    })
  }
}
