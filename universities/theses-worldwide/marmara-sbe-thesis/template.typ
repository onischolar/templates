#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=str(meta.at(k,default:d))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named and meta.authors.len()>0{meta.authors.map(a=>a.name).join(", ")}else{""}
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"}
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)}else if c.has("children"){c.children.map(upc).join()}else{upper(c)}
  let titlecase(c)=if c.has("text"){
    c.text.split(" ").map(w=>if w==""{w}else{up(w.clusters().first())+w.clusters().slice(1).join()}).join(" ")
  }else if c.has("children"){c.children.map(titlecase).join()}else{c}
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:2.5cm,numbering:none)
  set text(font:latin-serif,size:11pt,lang:"tr",fill:black,top-edge:1em,bottom-edge:0pt)
  // The 2023 guide's prose has 16pt baseline-to-baseline at 11pt.
  set par(first-line-indent:0pt,justify:true,leading:5pt,spacing:11pt)
  let cl(c,size:12pt,weight:"regular")=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    align(center,text(size:size,weight:weight,c))
  })
  let cover-field(y,h,c,size:12pt,weight:"regular")=place(top+center,dy:y,block(width:100%,height:h,above:0pt,below:0pt,align(center+horizon,text(size:size,weight:weight,c))))
  let institution()=stack(dir:ttb,spacing:2pt,cl([T.C.]),cl([MARMARA ÜNİVERSİTESİ]),cl([SOSYAL BİLİMLER ENSTİTÜSÜ]),cl(up(g("department"))),cl(up(g("program"))))
  {
    set par(first-line-indent:0pt,justify:false)
    if named and has("cover-logo"){
      place(top+left,{
        show figure:set figure(outlined:false)
        show figure:f=>f.body
        show image:set image(height:18mm)
        s("cover-logo")
      })
    }
    place(top+center,dy:64pt,institution())
    cover-field(252pt,91pt,up(meta.title),size:14pt,weight:"bold")
    cover-field(348pt,30pt,degree)
    cover-field(440pt,65pt,up(names))
    cover-field(675pt,40pt,if g("year")!=""{"İstanbul, "+g("year")}else{"İstanbul"})
    v(1pt,weak:false)
    next()
  }
  counter(figure.where(kind:image)).update(0)
  {
    set par(first-line-indent:0pt,justify:false)
    place(top+center,dy:0pt,institution())
    cover-field(147pt,90pt,up(meta.title),size:14pt,weight:"bold")
    cover-field(230pt,30pt,degree)
    cover-field(322pt,65pt,up(names))
    if named{
      place(top+center,dy:449pt,block(width:68%,{
        cl([Tez Savunma Jürisi])
        v(14pt)
        let members=g("committee").split("\n").filter(x=>x!="")
        grid(columns:(15pt,auto,7pt,1fr),align:left+top,row-gutter:9pt,
          [1.],[Tez Danışmanı],[:],g("advisor"),
          ..range(if phd{4}else{2}).map(i=>([#(i+2).],[Üye],[:],members.at(i,default:""))).flatten())
      }))
    }
    cover-field(675pt,40pt,if g("year")!=""{"İstanbul, "+g("year")}else{"İstanbul"})
    v(1pt,weak:false)
    next()
  }
  let footer(kind)=context {
    let start=query(metadata.where(value:if kind=="i"{"marmara-front"}else{"marmara-body"})).first().location().page()
    let n=here().page() - start + 1
    align(center,text(size:10pt,if kind=="i"{numbering("i",n)}else{str(n)}))
  }
  set page(numbering:"i",footer:footer("i"),header:none,footer-descent:6.47mm)
  counter(page).update(1)
  metadata("marmara-front")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:0pt,below:30pt,sticky:true)
  let front(c,centered:true)=align(if centered{center}else{left},heading(numbering:none,outlined:true,level:1,c))
  let abstract(en:false)={
    v(63pt)
    {show heading:set block(above:0pt,below:13.6pt,sticky:true);front(if en{[ABSTRACT]}else{[ÖZET]})}
    cl(if en{upper(g("title_en",d:meta.title))}else{up(meta.title)},weight:"bold")
    v(16pt)
    s(if en{"abstract-en"}else{"abstract"})
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{v(16pt);block([#strong(if en{[Keywords:]}else{[Anahtar Kelimeler:]}) #kw.join(", ")])}
    next()
  }
  if has("abstract"){abstract()}
  if has("abstract-en"){abstract(en:true)}
  if named and (has("preface") or has("acknowledgements")){
    v(63pt)
    front([ÖNSÖZ])
    if has("preface"){s("preface")}
    if has("acknowledgements"){s("acknowledgements")}
    v(44pt)
    align(right,stack(dir:ttb,spacing:6pt,names,if g("year")!=""{"İstanbul, "+g("year")}else{"İstanbul"}))
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    front([İÇİNDEKİLER])
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    show outline.entry:e=>link(e.element.location(),block(width:100%,inset:(left:if e.level>1{(e.level - 1)*.5cm}else{0pt}),[
      #e.prefix() #if e.level>1 or e.element.numbering=="Ek 1:"{titlecase(e.body())}else{upc(e.body())} #box(width:1fr,repeat[.]) #e.page()
    ]))
    outline(title:none,depth:4,indent:auto)
    next()
  }
  if has("abbreviations"){front([KISALTMALAR],centered:false);s("abbreviations");next()}
  let lists(t,target)=context if query(target).len()>0{
    front(t);set par(leading:5pt,spacing:5pt);outline(title:none,target:target);next()
  }
  lists([TABLOLAR LİSTESİ],figure.where(kind:table,outlined:true))
  lists([ŞEKİLLER LİSTESİ],figure.where(kind:image,outlined:true))
  if has("graphs-list"){front([GRAFİKLER LİSTESİ]);s("graphs-list");next()}
  if has("maps-list"){front([HARİTALAR LİSTESİ]);s("maps-list");next()}
  set page(numbering:"1",footer:footer("1"))
  counter(page).update(1)
  metadata("marmara-body")
  counter(heading).update(0)
  set figure(numbering:"1",gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  show figure:set block(above:16pt,below:16pt)
  show figure:set align(left)
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table.cell:it=>align(left+top,it)
  set math.equation(numbering:"(1)",supplement:[Denklem])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:true,leading:3pt,spacing:3pt)
  set footnote.entry(clearance:12pt)
  {
    set heading(numbering:"1.1.")
    show heading.where(level:1):h=>{
      next()
      v(30pt,weak:false)
      block(width:100%,above:0pt,below:30pt,sticky:true,align(center,text(size:12pt,weight:"bold",[#numbering(h.numbering,..counter(heading).at(h.location())) #upc(h.body)])))
    }
    show heading.where(level:2):h=>block(above:15pt,below:7.5pt,sticky:true,text(size:12pt,weight:"bold",[#numbering(h.numbering,..counter(heading).at(h.location())) #titlecase(h.body)]))
    show heading.where(level:3):h=>block(above:15pt,below:7.5pt,sticky:true,text(size:12pt,weight:"bold",[#numbering(h.numbering,..counter(heading).at(h.location())) #titlecase(h.body)]))
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):h=>block(above:15pt,below:7.5pt,sticky:true,text(size:12pt,weight:"bold",[#numbering(h.numbering,..counter(heading).at(h.location())) #titlecase(h.body)]))
    s("body")
  }
  if has("bibliography"){
    next()
    front([KAYNAKLAR])
    render-bib(s("bibliography"),size:11pt,leading:5pt,entry-spacing:11pt,hanging-indent:1cm)
  }
  if has("appendix"){
    next()
    front([EKLER])
    let first=state("marmara-first-app",true)
    counter(heading).update(0)
    set heading(numbering:"Ek 1:")
    show heading.where(level:1):h=>context {
      if first.get(){first.update(false)}else{next()}
      block(above:15pt,below:15pt,sticky:true,text(size:12pt,weight:"bold",[#numbering(h.numbering,..counter(heading).at(h.location())) #titlecase(h.body)]))
    }
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Ek]}
    a
  }
}
