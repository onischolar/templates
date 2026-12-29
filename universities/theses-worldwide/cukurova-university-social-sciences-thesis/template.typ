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
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree=g("degree",d:"master")
  let deg-tr=(master:"YÜKSEK LİSANS TEZİ",doctor:"DOKTORA TEZİ",art:"SANATTA YETERLİK TEZİ").at(degree)
  let deg-en=(master:"Master’s Thesis",doctor:"Ph.D. Thesis",art:"Proficiency in Art Thesis").at(degree)
  let mode=g("export_mode",d:"complete")
  let lead=8.7pt
  let single=1.8pt
  let new()=pagebreak(weak:true)
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let ttr=if tr{meta.title}else{g("title_tr")}
  let ten=if tr{g("title_en")}else{meta.title}
  let font=if g("font_choice")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let hdr(n)=context align(right,counter(page).display(n))
  let substantive=has(author) or ("body","approval","ethics","abstract","abstract-tr","abstract-en","preface","acknowledgements","symbols","abbreviations","bibliography","bib_manual","appendix","cv","vita").any(k=>has(s(k)))
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  show:oni-academic-defaults
  show:oni-figures
  let app-label=l([Ek],[Appendix])
  let app-select=heading.where(level:1,supplement:app-label)
  show ref:r=>context{
    if r.element!=none and r.element.func()==heading and r.element.level==1 and r.element.supplement==app-label and query(app-select).len()==1{
      link(r.target,app-label)
    }else{r}
  }
  show outline.entry:e=>context{
    if e.element.func()==heading and e.element.level==1 and e.element.supplement==app-label and query(app-select).len()==1{
      link(e.element.location(),e.indented(app-label,[#e.element.body #box(width:1fr,repeat([.])) #e.page()]))
    }else{e}
  }
  set page(paper:"a4",margin:(left:35mm,right:25mm,y:25mm),numbering:none)
  set text(font:font,size:12pt,top-edge:1em,bottom-edge:0pt,lang:l("tr","en"),hyphenate:false)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:lead,justify:true)
  let front(h,listed:true)={
    show heading:set text(weight:"bold",size:12pt)
    show heading:set block(width:100%,sticky:true,above:0pt,below:20.7pt)
    show heading.where(level:1):it=>align(center,it.body)
    heading(numbering:none,outlined:listed,h)
  }
  let at=if tr{pair(s("abstract"),s("abstract-tr"))}else{s("abstract-tr")}
  let ae=if tr{s("abstract-en")}else{pair(s("abstract"),s("abstract-en"))}
  let kt=if tr{meta.keywords_list}else{g("keywords_tr").split(",").map(str.trim).filter(has)}
  let ke=if tr{meta.keywords_en_list}else{meta.keywords_list}
  let abstract(t,c,keys,is-tr)={
    front(if is-tr{[ÖZET]}else{[ABSTRACT]})
    set text(lang:if is-tr{"tr"}else{"en"})
    align(center,{
      set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
      if has(t){strong(if is-tr{up(t)}else{upper(t)});v(13.8pt)}
      if has(author){strong(up(author));v(13.8pt)}
      (if is-tr{(if degree=="master"{"Yüksek Lisans Tezi"}else if degree=="doctor"{"Doktora Tezi"}else{"Sanatta Yeterlik Tezi"})}else{deg-en},g("department")).filter(has).join(", ")
      if has(pv("advisor")){parbreak();[#if is-tr{[Danışman:]}else{[Supervisor:]} #pv("advisor")]}
      if has(pv("coadvisor")){parbreak();[#if is-tr{[Eş Danışman:]}else{[Co-supervisor:]} #pv("coadvisor")]}
      let dt=if is-tr{g("month_year")}else{g("month_year_en")}
      if has(dt) or has(g("pages")){parbreak();(dt,if has(g("pages")){g("pages")+(if is-tr{" sayfa"}else{" pages"})}else{""}).filter(has).join(", ")}
    })
    v(13.8pt)
    c
    if keys.len()>0{parbreak();[#strong(if is-tr{[Anahtar kelimeler:]}else{[Keywords:]}) #keys.join(", ")]}
  }
  if mode in ("abstract-tr","abstract-en"){
    if mode=="abstract-tr"{abstract(ttr,at,kt,true)}else{abstract(ten,ae,ke,false)}
    return
  }
  let city=if has(g("year")){[ADANA / #g("year")]}else{[ADANA]}
  let institution={
    [TÜRKİYE CUMHURİYETİ \ ÇUKUROVA ÜNİVERSİTESİ \ SOSYAL BİLİMLER ENSTİTÜSÜ]
    if has(g("department")){parbreak();[#up(g("department")) ANA BİLİM DALI]}
  }
  let title=if has(ttr){up(ttr)}else{upper(meta.title)}
  let jury=pv("jury").split(";").map(str.trim).filter(has)
  if mode=="print" and substantive{
    align(center,{
      set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
      set text(weight:"bold")
      institution
      v(1fr);title
      v(1fr);if has(author){up(author)}
      v(1fr);deg-tr
      v(1fr);city
    })
    new()
  }
  align(center,{
    set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
    set text(weight:"bold")
    institution
    v(1fr);title
    v(1fr);if has(author){up(author)}
    if named and (has(pv("advisor")) or jury.len()>0 or has(pv("coadvisor"))){
      v(12mm)
      let label(n,r)=if has(n){grid(columns:(35mm,1fr),column-gutter:5mm,align:left, r,n)}
      label(pv("advisor"),[Danışman:])
      label(pv("coadvisor"),[Eş Danışman:])
      for j in jury{v(7pt);label(j,[Jüri Üyesi:])}
    }
    v(1fr);deg-tr
    v(1fr);city
  })
  if not substantive{return}
  new()
  counter(page).update(2)
  set page(numbering:"i",header:hdr("i"),footer:none)
  if named and (has(author) or has(s("approval")) or has(pv("advisor"))){
    strong[Çukurova Üniversitesi Sosyal Bilimler Enstitüsü Müdürlüğüne;]
    parbreak()
    [Bu çalışma, jürimiz tarafından #if has(g("department")){[#g("department") Ana Bilim Dalında]} #deg-tr olarak kabul edilmiştir.]
    if has(s("approval")){parbreak();s("approval")}
    let signature(n,r)=if has(n){
      v(5mm)
      grid(columns:(34mm,1fr,36mm),column-gutter:3mm,align:(left+top,left+top,right+bottom),r,n,block(height:10mm,align(bottom,line(length:35mm))))
    }
    signature(pv("advisor"),[Danışman:])
    signature(pv("coadvisor"),[Eş Danışman:])
    for j in jury{signature(j,[Jüri Üyesi:])}
    v(6mm)
    strong[ONAY]
    parbreak()
    [Yukarıdaki imzaların, adı geçen öğretim elemanlarına ait olduklarını onaylarım.]
    v(15mm)
    align(right,[#pv("director") \ Enstitü Müdürü])
    v(6mm)
    [#strong[NOT:] Bu tezde kullanılan ve başka kaynaktan yapılan bildirişlerin, çizelge, şekil ve fotoğrafların kaynak gösterilmeden kullanımı, 5846 sayılı Fikir ve Sanat Eserleri Kanunu’ndaki hükümlere tabidir.]
    new()
  }
  if named and (has(author) or has(s("ethics"))){
    front([ETİK BEYANI],listed:false)
    [Çukurova Üniversitesi Sosyal Bilimler Enstitüsü Tez Yazım Kurallarına uygun olarak hazırladığım bu tez çalışmasında;]
    for p in ([Tez içinde sunduğum verileri, bilgileri ve dokümanları akademik ve etik kurallar çerçevesinde elde ettiğimi,],[Tüm bilgi, belge, değerlendirme ve sonuçları bilimsel etik ve ahlak kurallarına uygun olarak sunduğumu,],[Tez çalışmasında yararlandığım eserlerin tümüne uygun atıfta bulunarak kaynak gösterdiğimi,],[Kullanılan verilerde ve ortaya çıkan sonuçlarda herhangi bir değişiklik yapmadığımı,],[Bu tezde sunduğum çalışmanın özgün olduğunu,]){parbreak();p}
    parbreak()
    [bildirir, aksi bir durumda aleyhime doğabilecek tüm hak kayıplarını kabullendiğimi beyan ederim.]
    if has(s("ethics")){parbreak();s("ethics")}
    v(18mm)
    align(right,[#pv("signing_date") \ İMZA \ #author])
    new()
  }
  counter(page).update(4)
  if has(at) or kt.len()>0{abstract(ttr,at,kt,true);new()}
  if has(ae) or ke.len()>0{abstract(ten,ae,ke,false);new()}
  if named and (has(s("preface")) or has(pv("funding")) or has(s("acknowledgements"))){
    front([ÖN SÖZ])
    pair(s("preface"),s("acknowledgements"))
    if has(pv("funding")){parbreak();pv("funding")}
    new()
  }
  front([İÇİNDEKİLER],listed:false)
  align(right,[Sayfa])
  set par(first-line-indent:0pt,leading:lead,spacing:lead)
  outline(title:none,depth:5,indent:6mm)
  new()
  if has(s("symbols")) or has(s("abbreviations")){front([KISALTMALAR]);s("symbols");parbreak();s("abbreviations");new()}
  context{
    for (t,k) in (([TABLOLAR LİSTESİ],table),([ŞEKİLLER LİSTESİ],image)){
      if query(figure.where(kind:k)).any(f=>f.caption!=none){front(t);align(right,[Sayfa]);outline(title:none,target:figure.where(kind:k));new()}
    }
    if query(heading.where(supplement:l([Ek],[Appendix]))).len()>0{
      front([EKLER LİSTESİ])
      align(right,[Sayfa])
      outline(title:none,target:heading.where(supplement:l([Ek],[Appendix])),depth:1)
      new()
    }
  }
  counter(page).update(1)
  set page(numbering:"1",header:hdr("1"),footer:none)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:lead,justify:true)
  counter(heading).update(0)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:single)
  show heading:set block(width:100%,sticky:true,above:28pt,below:27.6pt)
  show heading.where(level:1):h=>{
    new()
    block(width:100%,sticky:true,below:34.5pt,align(center,if tr{show regex("[iı]"):x=>up(x.text);show text:upper;h}else{show text:upper;h}))
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.caption.where(kind:table):c=>context block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    [#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}]
    linebreak()
    emph(c.body)
  })
  show figure.caption.where(kind:image):c=>context block(width:100%,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    [#emph[#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}.] #c.body]
  })
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single)
  set table(align:left+top,inset:5pt)
  set math.equation(numbering:"(1)",number-align:right)
  show quote.where(block:true):set block(inset:(left:13mm))
  show quote.where(block:true):set par(leading:single,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  s("body")
  if has(s("bibliography")) or has(s("bib_manual")){
    new();front(l([KAYNAKÇA],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    new()
    front(l([EKLER],[APPENDICES]))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      block(width:100%,sticky:true,above:13.8pt,below:lead,align(center,strong(context [#app-label #if query(app-select).len()>1{[ #counter(heading).display(h.numbering)]} #h.body])))
    }
    s("appendix")
  }
  if named and (has(s("cv")) or has(s("vita"))){new();front([ÖZGEÇMİŞ]);pair(s("cv"),s("vita"))}
}
