#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=str(meta.at(k,default:d))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"}
  let degree-en=if phd{"Doctoral Thesis"}else{"Master’s Thesis"}
  let sans=g("font_choice",d:"serif")=="sans"
  let size=if sans{11pt}else{12pt}
  let lead=if sans{8pt}else{8.7pt}
  let bas=size+lead
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)}else if c.has("children"){c.children.map(upc).join()}else{upper(c)}
  let titlecase(c)=if c.has("text"){
    c.text.split(" ").map(w=>if w==""{w}else{up(w.clusters().first())+w.clusters().slice(1).join()}).join(" ")
  }else if c.has("children"){c.children.map(titlecase).join()}else{c}
  let ord(n)=("BİRİNCİ","İKİNCİ","ÜÇÜNCÜ","DÖRDÜNCÜ","BEŞİNCİ","ALTINCI","YEDİNCİ","SEKİZİNCİ","DOKUZUNCU","ONUNCU").at(n - 1,default:str(n)+".")
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:if sans{("Arial",)+latin-sans}else{latin-serif},lang:"tr",size:size,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(top:3cm,bottom:3cm,left:4cm,right:2.5cm),numbering:none)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1.25cm,all:true),justify:true)
  let center-text(c,sz:size,weight:"bold")=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false)
    align(center,text(size:sz,weight:weight,c))
  })
  let cover-field(y,h,c,sz:16pt,weight:"regular")=place(top+center,dy:y,block(width:100%,height:h,above:0pt,below:0pt,align(center+horizon,text(size:sz,weight:weight,c))))
  for outer in (true,false){
    {
      set par(first-line-indent:0pt,justify:false,leading:10.15pt,spacing:10.15pt)
      stack(dir:ttb,spacing:10.15pt,center-text([T.C.],sz:14pt),center-text([DOKUZ EYLÜL ÜNİVERSİTESİ],sz:14pt),center-text([SOSYAL BİLİMLER ENSTİTÜSÜ],sz:14pt),
        center-text(up(g("department")),sz:14pt),center-text(up(g("program")),sz:14pt),center-text(up(degree),sz:14pt))
      cover-field(215pt,106pt,up(meta.title),weight:"bold")
      cover-field(362pt,72pt,names)
      if named and g("advisor")!=""{
        cover-field(478pt,85pt,stack(dir:ttb,spacing:11.6pt,strong[Danışman],g("advisor"),
          if g("coadvisor")!=""{[2. Danışman: #g("coadvisor")]}))
      }
      cover-field(610pt,48pt,if outer{g("year")}else{if g("year")!=""{"İZMİR - "+g("year")}else{"İZMİR"}},sz:14pt,weight:"bold")
      next()
    }
  }
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:0pt,below:bas+lead,sticky:true)
  let front-title(c,listed:true,centered:false)=align(if centered{center}else{left},heading(level:1,numbering:none,outlined:listed,c))
  if named and has("approval"){
    set page(numbering:none,header:none,footer:none)
    metadata("deu-approval")
    front-title([TEZ ONAY SAYFASI],listed:false)
    s("approval")
    next()
  }
  let app-start=metadata("deu-app-start")
  let app-end=metadata("deu-app-end")
  let footer(kind)=context {
    let p=here().page()
    let start=query(metadata.where(value:if kind=="i"{"deu-front"}else if kind=="1"{"deu-body"}else{"deu-app-start"})).first().location().page()
    let n=p - start + if kind=="i"{3}else{1}
    if kind!="app" or query(metadata.where(value:"deu-app-end")).first().location().page()>start{
      align(right,text(size:size,if kind=="i"{numbering("i",n)}else if kind=="app"{[ek s.#n]}else{str(n)}))
    }
  }
  set page(numbering:"i",header:none,footer:footer("i"),footer-descent:7.5mm)
  counter(page).update(3)
  metadata("deu-front")
  if named{
    v(12pt)
    front-title([YEMİN METNİ],centered:true)
    if has("declaration"){s("declaration")}else{
      [#degree olarak sunduğum “#meta.title” adlı çalışmanın, tarafımdan, akademik kurallara ve etik değerlere uygun olarak yazıldığını ve yararlandığım eserlerin kaynakçada gösterilenlerden oluştuğunu, bunlara atıf yapılarak yararlanılmış olduğunu belirtir ve bunu onurumla doğrularım.]
    }
    v(60pt)
    align(right,stack(dir:ttb,spacing:lead,g("declaration_date"),names,[İmza]))
    next()
  }
  let abstract(en:false)={
    {
      set text(weight:"bold")
      set par(leading:lead,spacing:lead)
      let cap=if en{[ABSTRACT]}else{[ÖZET]}
      {
        show heading:set block(above:0pt,below:lead,sticky:true)
        front-title(cap,centered:true)
      }
      stack(dir:ttb,spacing:lead,
        center-text(if en{degree-en}else{degree}),
        ..if en and phd{(center-text([Doctor of Philosophy (PhD)]),)}else{()},
        center-text(if en{g("title_en",d:meta.title)}else{meta.title}),
        ..if named{(center-text(names),)}else{()})
      v(bas)
      stack(dir:ttb,spacing:lead,
        center-text(if en{[Dokuz Eylül University]}else{[Dokuz Eylül Üniversitesi]}),
        center-text(if en{[Graduate School of Social Sciences]}else{[Sosyal Bilimler Enstitüsü]}),
        center-text(if en{g("department_en")}else{g("department")}),
        center-text(if en{g("program_en")}else{g("program")}))
      v(bas)
      s(if en{"abstract-en"}else{"abstract"})
      let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
      if kw.len()>0{v(bas);block({set par(first-line-indent:0pt);[#if en{[Keywords:]}else{[Anahtar Kelimeler:]} #kw.join(", ").]})}
    }
    next()
  }
  if has("abstract"){abstract()}
  if has("abstract-en"){abstract(en:true)}
  let initial-app=state("deu-appendix",false)
  let legal-body(t)=t in ([GİRİŞ],[Giriş],[SONUÇ],[Sonuç],[Sonuç ve Öneriler],[SONUÇ VE ÖNERİLER])
  let appendix-title=metadata("deu-app-title")
  context if query(heading.where(outlined:true)).len()>0{
    center-text(up(meta.title),sz:size,weight:"regular")
    v(bas)
    front-title([İÇİNDEKİLER],centered:true)
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    let folio-for(loc)={
      let p=loc.page()
      let pre=query(metadata.where(value:"deu-front")).first().location().page()
      let body=query(metadata.where(value:"deu-body")).first().location().page()
      if p < body{numbering("i",p - pre + 3)}else{str(p - body + 1)}
    }
    let row(t,pg,loc,indent:0pt)=link(loc,block(width:100%,inset:(left:indent),grid(columns:(1fr,36pt),align:(left,right),t,pg)))
    let a=query(metadata.where(value:"deu-approval")).first(default:none)
    if a!=none{row([TEZ ONAY SAYFASI],"ii",a.location())}
    for h in query(heading.where(outlined:true)){
      if initial-app.at(h.location()){continue}
      let c=counter(heading).at(h.location()).first(default:1)
      if h.level==1 and h.numbering!=none and not legal-body(h.body){
        v(bas)
        center-text([#ord(c) BÖLÜM\ #upc(h.body)])
        v(bas)
      }else{
        let t=if h.level==1{upc(h.body)}else if h.level==2{[#numbering(h.numbering,..counter(heading).at(h.location())) #upc(h.body)]}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #titlecase(h.body)]}
        row(t,folio-for(h.location()),h.location(),indent:if h.level<=2{0pt}else{(h.level - 2)*1cm})
      }
    }
    if has("appendix"){
      let m=query(metadata.where(value:"deu-app-title")).first()
      row(if query(heading.where(level:1)).filter(h=>initial-app.at(h.location())).len()==1{[EK]}else{[EKLER]},[],m.location())
    }
    next()
  }
  if has("abbreviations"){front-title([KISALTMALAR]);s("abbreviations");next()}
  let lists(t,kind)=context {
    let target=query(figure.where(kind:kind,outlined:true))
    if target.len()>0{
      front-title(t)
      show outline.entry:it=>{
        let f=it.element
        let p=if initial-app.at(f.location()){
          let origin=query(metadata.where(value:"deu-app-start")).first().location().page()
          if query(metadata.where(value:"deu-app-end")).first().location().page()>origin{[ek s.#(f.location().page() - origin + 1)]}else{[]}
        }else{[s. #it.page()]}
        link(f.location(),block(width:100%,grid(columns:(1fr,auto),align:(left,right),[
          #strong[#f.supplement #counter(figure.where(kind:kind)).at(f.location()).first():] #f.caption.body
        ],p)))
      }
      outline(title:none,target:figure.where(kind:kind,outlined:true))
      next()
    }
  }
  lists([TABLOLAR LİSTESİ],table)
  lists([ŞEKİLLER LİSTESİ],image)
  if has("appendix"){
    context {
      front-title([EKLER LİSTESİ])
      let app=query(metadata.where(value:"deu-app-start")).first().location().page()
      let multi=query(metadata.where(value:"deu-app-end")).first().location().page()>app
      for h in query(heading.where(level:1)).filter(h=>initial-app.at(h.location())){
        let n=counter(heading).at(h.location()).first()
        link(h.location(),block(width:100%,grid(columns:(1fr,auto),align:(left,right),[#strong[EK #n:] #h.body],if multi{[ek s.#(h.location().page() - app + 1)]}else{[]})))
      }
    }
    next()
  }
  set page(numbering:"1",footer:footer("1"),footer-descent:7.5mm)
  counter(page).update(1)
  metadata("deu-body")
  counter(heading).update(0)
  set figure(numbering:"1",gap:lead)
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:size - 1pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,context [#strong[#it.supplement #it.counter.display(it.numbering):] #it.body]))
  show figure:set block(above:bas,below:bas)
  show figure:set align(left)
  // Engine notes are 0.85em; DEÜ requires exactly one point below the body size.
  show figure:set text(size:(size - 1pt)/0.85)
  set table(align:left+top,stroke:.5pt)
  show table.cell:set text(size:size - 1pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table.cell:it=>align(left+top,it)
  show table:it=>align(left,it)
  set math.equation(numbering:"(1)",supplement:[Denklem])
  set footnote.entry(gap:2pt,clearance:12pt,separator:line(length:25%,stroke:.5pt))
  show footnote.entry:set text(size:if sans{9pt}else{10pt})
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show quote.where(block:true):it=>block(inset:(x:1cm),{
    set text(size:size - 1pt,style:"italic")
    set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
    it.body
  })
  {
    set heading(numbering:"1.1.")
    show heading:set block(above:bas+lead,below:bas+lead,sticky:true)
    show heading.where(level:1):h=>{
      next()
      let n=counter(heading).at(h.location()).first()
      if legal-body(h.body){
        block(above:0pt,below:bas+lead,sticky:true,text(weight:"bold",upc(h.body)))
        if h.body in ([GİRİŞ],[Giriş]){counter(heading).update(0)}
      }else{
        set par(leading:lead,spacing:lead)
        block(width:100%,above:0pt,below:bas+lead,sticky:true,align(center,text(weight:"bold",[#ord(n) BÖLÜM\ #upc(h.body)])))
      }
    }
    show heading.where(level:2):h=>block(above:bas+lead,below:bas+lead,sticky:true,text(weight:"bold",[#numbering(h.numbering,..counter(heading).at(h.location())) #upc(h.body)]))
    show heading.where(level:3):h=>block(above:bas+lead,below:bas+lead,sticky:true,inset:(left:1.25cm),text(weight:"bold",[#numbering(h.numbering,..counter(heading).at(h.location())) #titlecase(h.body)]))
    show heading.where(level:4):h=>block(above:bas+lead,below:bas+lead,sticky:true,inset:(left:1.25cm),text(weight:"bold",[#numbering(h.numbering,..counter(heading).at(h.location())) #titlecase(h.body)]))
    s("body")
  }
  if has("bibliography"){
    next()
    front-title([KAYNAKÇA])
    render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:bas+lead,hanging-indent:0pt)
  }
  if has("appendix"){
    next()
    set page(numbering:none,footer:none)
    appendix-title
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    let count=ns.filter(top).len()
    place(center+horizon,dx:-.75cm,text(size:20pt,weight:"bold",if count>1{[EKLER]}else{[EK]}))
    v(1pt,weak:false)
    next()
    set page(numbering:"1",footer:footer("app"))
    app-start
    initial-app.update(true)
    counter(heading).update(0)
    set heading(numbering:"EK 1.")
    show heading.where(level:1):h=>{
      next()
      let n=counter(heading).at(h.location()).first()
      block(above:0pt,below:2*bas+lead,sticky:true,[#strong[EK #n:] #h.body])
    }
    if count==0{heading(level:1)[Ek]}
    a
    app-end
  }
}
