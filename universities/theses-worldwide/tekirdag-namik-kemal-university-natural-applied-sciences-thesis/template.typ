#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={

  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=if named{g(k)}else{""}
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree=g("degree",d:"master")
  let doctor=degree=="doctor"
  let deg=if doctor{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}
  let dep=g("department")
  let adv=priv("advisor")
  let co=priv("coadvisor")
  let date=g("date")
  let jury=priv("jury").split(";").map(str.trim).filter(has)
  let up(v)=upper(v.replace("i","İ").replace("ı","I"))
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let single=1.8pt
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  show: oni-academic-defaults.with(continued:(none,"(devamı)","(devamı)"),repeat-caption:true)
  show: oni-figures
  set page(paper:"a4",margin:(left:30mm,right:20mm,y:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let row(v)=if has(v){v;parbreak()}
  let front(t,outlined:true)={
    show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:12pt)
    show heading.where(level:1):it=>align(center,it.body)
    heading(level:1,numbering:none,outlined:outlined,t)
  }

  if g("export_mode",d:"complete")=="complete"{
    v(1fr)
    align(center,{
      strong(up(meta.title));v(12pt)
      row(if has(author){strong(up(author))}else{none})
      row(if has(dep){strong([#dep Anabilim Dalı])}else{none})
      strong(deg);v(12pt)
      if has(adv){row(strong([Danışman: #adv]))}
      if has(co){row(strong([İkinci Danışman: #co]))}
      if has(date){row(strong(date))}
    })
    next()
  }
  align(center,{
    strong[T.C. \ TEKİRDAĞ NAMIK KEMAL ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ]
    v(8mm)
    image("assets/emblem.png",width:26.7mm,alt:"Tekirdağ Namık Kemal Üniversitesi")
    v(8mm)
    strong(up(meta.title))
    v(1fr)
    row(if has(author){up(author)}else{none})
    if has(priv("orcid")){row([ORCID: #priv("orcid")])}
    v(1fr)
    if has(dep){row(strong([#up(dep) ANABİLİM DALI]))}
    strong(if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]});parbreak()
    if has(adv){row([Danışman: #adv])}
    if has(co){row([İkinci Danışman: #co])}
    v(1fr)
    row(date)
    [Her hakkı saklıdır.]
  })
  next()
  if named and (has(author) or has(s("declaration"))){
    front([BİLİMSEL ARAŞTIRMA VE YAYIN ETİĞİ KURALLARINA UYUM BEYANI],outlined:false)
    set par(leading:lead,spacing:lead,justify:true)
    {
      [Tekirdağ Namık Kemal Üniversitesi #dep Anabilim Dalında #deg olarak sunulan ve Fen Bilimleri Enstitüsü Lisansüstü Tez Yazım Kurallarına uygun olarak hazırlanan “#meta.title” isimli bu tez çalışmasıyla ilgili olarak;]
      list([Bu tez çalışmasının tarafımca hazırlanan özgün bir çalışma olduğunu,])
      list([Hazırlık, veri toplama, analiz ve bulguların sunumu olmak üzere tüm aşamalarında “bilimsel araştırma ve yayın etiği kurallarına” uygun davrandığımı,])
      list([Bu çalışma kapsamında elde edilmemiş olan tüm veri ve bilgiler için bilimsel normlara uygun kaynak gösterdiğimi ve bu kaynaklara tezin “Kaynaklar” bölümünde yer verdiğimi,])
      list([Tez çalışmamın Tekirdağ Namık Kemal Üniversitesinde kullanılan “bilimsel intihal programı” ile tarandığını ve öngörülen standartları karşıladığını,])
      list([Çizelgede verilen bilgilerin doğruluğunu,])
      table(columns:(1fr,auto,1fr,auto,1fr,auto),align:left+top,inset:3pt,[Şekil Sayısı],context str(query(figure.where(kind:image)).len()),[Çizelge Sayısı],context str(query(figure.where(kind:table)).len()),[Kaynak Sayısı],priv("reference_count"),[Ek Sayısı],priv("appendix_count"),[Sayfa Sayısı],priv("page_count"),[Tez Savunma Tarihi],priv("defense_date"))
      [bildirir, aksi bir durumda aleyhime doğabilecek tüm hak kayıplarını kabullendiğimi beyan ederim.]
      if has(s("declaration")){parbreak();s("declaration")}
    }
    v(10mm)
    align(right,[(İmza) \ #author \ #priv("defense_date")])
    next()
  }
  if named and has(priv("funding")){
    front([ARAŞTIRMA FONU DESTEĞİ BEYANI],outlined:false)
    set par(leading:lead,spacing:lead,justify:true)
    [Tekirdağ Namık Kemal Üniversitesi #dep Anabilim Dalında #deg olarak sunulan ve Fen Bilimleri Enstitüsü Lisansüstü Tez Yazım Kurallarına uygun olarak hazırlanan bu tez çalışması; #priv("funding") tarafından #priv("funding_number") numaralı proje ile desteklenmiştir.]
    v(18mm)
    align(right,[(İmza) \ #author \ #priv("defense_date")])
    next()
  }
  if named and (has(author) or has(s("approval"))){
    front([JÜRİ VE ENSTİTÜ ONAYI],outlined:false)
    set par(leading:single,spacing:single,justify:true)
    [#author tarafından hazırlanan “#meta.title” isimli bu çalışma, #priv("defense_date") tarihinde aşağıdaki jüri tarafından #if has(priv("decision")){[#priv("decision") ile]} Tekirdağ Namık Kemal Üniversitesi #dep Anabilim Dalında #if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]} olarak kabul edilmiştir.]
    if has(s("approval")){parbreak();s("approval")}
    let members=(adv,).filter(has)+jury
    for (i,j) in members.enumerate(){
      v(6mm)
      strong(if i==0{[Danışman:]}else if i==1{[Başkan:]}else{[Üye:]})
      [ #j];parbreak()
      if i==0 and has(priv("advisor_affiliation")){priv("advisor_affiliation");parbreak()}
      [Bu tezin #deg olması için gerekli şartları sağladığını onaylıyorum.]
      v(7mm)
      align(right,line(length:37mm))
    }
    v(5mm)
    [Jüri tarafından kabul edilen bu tezin #deg olması için gerekli şartları yerine getirdiğini Enstitü Yönetim Kurulu adına onaylıyorum.]
    v(8mm)
    align(right,{line(length:45mm);parbreak();row(priv("director"));[Fen Bilimleri Enstitüsü Müdürü]})
    next()
  }
  counter(page).update(1)
  set page(numbering:"i",footer:context align(center,counter(page).display("i")))

  let tr=meta.lang_code=="tr"
  let main=s("abstract")
  let local=s("abstract-tr")
  let eng=s("abstract-en")
  let abs-tr=if tr and has(main){if has(local) and local!=main{main+parbreak()+local}else{main}}else{local}
  let abs-en=if not tr and has(main){if has(eng) and eng!=main{main+parbreak()+eng}else{main}}else{eng}
  let abstract(c,ist)=if has(c){
    set text(lang:if ist{"tr"}else{"en"})
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    align(center,{
      let ti=if ist==tr{meta.title}else{g("title_other")}
      if has(ti){row(strong(if ist{up(ti)}else{upper(ti)}))}
      row(author)
      let d=if ist==tr{dep}else{g("department_other")}
      if has(d){row(if ist{[#d Anabilim Dalı]}else{[Department of #d]})}
      row(if ist{deg}else if doctor{[PhD Thesis]}else{[MSc Thesis]})
      if has(adv){row([#if ist{[Danışman:]}else{[Supervisor:]} #adv])}
      if has(co){row([#if ist{[İkinci Danışman:]}else{[Co-Supervisor:]} #co])}
    })
    v(12pt)
    set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
    c
    let k=if ist==tr{g("keywords_list",d:()).join(", ")}else{g("keywords_other")}
    if has(k){parbreak();[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #k]}
    next()
  }
  abstract(abs-tr,true)
  abstract(abs-en,false)
  if has(s("body")){
    front([İÇİNDEKİLER])
    set par(leading:single,spacing:single)
    show outline.entry.where(level:1):set text(weight:"bold")
    show outline.entry.where(level:1):it=>context {
      let el=it.element
      let loc=el.location()
      if el.numbering!=none and el.supplement==[Ek]{
        link(loc,it.indented([EK-#numbering("1",counter(heading).at(loc).first()).],[#if el.body.func()==text{up(el.body.text)}else{upper(it.body())} #box(width:1fr,repeat[.]) #it.page()]))
      }else if el.numbering!=none{link(loc,it.indented(it.prefix(),[#if el.body.func()==text{up(el.body.text)}else{upper(it.body())} #box(width:1fr,repeat[.]) #it.page()]))}else{it}
    }
    outline(title:none,depth:5,indent:8mm)
    next()
  }
  let listing(t,target)=context if query(target).len()>0{front(t);outline(title:none,target:target);next()}
  listing([ÇİZELGELER DİZİNİ],figure.where(kind:table))
  listing([ŞEKİLLER DİZİNİ],figure.where(kind:image))
  if has(s("symbols")){front([SİMGELER DİZİNİ]);s("symbols");next()}
  if has(s("abbreviations")){front([KISALTMALAR DİZİNİ]);s("abbreviations");next()}
  if named and (has(s("preface")) or has(s("acknowledgements"))){
    front([TEŞEKKÜR])
    s("preface")
    if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,text(size:12pt,counter(page).display("1"))))
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:20.7pt,justify:true)
  set heading(numbering:"1.1.",supplement:[Bölüm])
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:lead)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show heading.where(level:1):set text(size:12pt,top-edge:12pt)
  show heading.where(level:1):it=>{
    next()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    context [#if it.numbering!=none{counter(heading).display(it.numbering);[ ]} #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]
  }
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Çizelge])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(left,[#it.supplement #it.counter.display(it.numbering). #it.body]))
  set table(inset:(x:3pt,y:4pt),align:left+top)
  show table.cell:set text(size:12pt,top-edge:12pt)
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  if has(s("introduction")){heading(level:1,[GİRİŞ]);s("introduction")}
  s("body")
  s("figures")
  s("tables")
  if has(s("conclusion")){heading(level:1,[SONUÇ VE ÖNERİLER]);s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    {show heading:set text(size:12pt,weight:"bold");show heading.where(level:1):it=>it.body;heading(level:1,numbering:none,[KAYNAKLAR])}
    set par(first-line-indent:0pt,leading:single,spacing:13.8pt,hanging-indent:5mm)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:13.8pt,hanging-indent:5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    
    counter(heading).update(0)
    set heading(numbering:"1.1.",supplement:[Ek])
    show heading.where(level:1):it=>{
      next()
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [EK-#counter(heading).display("1"). #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]
    }
    set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
  if has(s("ethics-decision")){next();front([ETİK KURUL ONAYI]);s("ethics-decision")}
  if named and has(s("publications")){next();front([TEZDEN ÜRETİLMİŞ ESERLER]);s("publications")}
  if named and has(s("vita")){next();front([ÖZGEÇMİŞ]);s("vita")}
}
