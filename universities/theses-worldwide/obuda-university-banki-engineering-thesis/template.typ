#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:[])
  let p(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let master=p("degree",default:"bachelor")=="master"
  let degree=if master{"Diplomamunka"}else{"Szakdolgozat"}
  let degree-in=if master{"diplomamunkában"}else{"szakdolgozatban"}
  let degree-for=if master{"diplomamunkáért"}else{"szakdolgozatért"}
  let school="Óbudai Egyetem"
  let faculty="Bánki Donát Gépész és Biztonságtechnikai Mérnöki Kar"
  let lead=8.7pt
  let uimage(body,alt)={
    show image:set image(alt:alt)
    show figure.where(kind:image):set figure(numbering:none,outlined:false)
    show figure.where(kind:image):it=>{
      let parts=oni-parts(it)
      if parts==none{it}else{parts.body}
    }
    body
  }
  let logo=s("logo")
  let emblem=s("cover-emblem")
  let front-header={
    set text(font:latin-sans,size:9pt)
    set par(first-line-indent:0pt,leading:1.4pt,spacing:1.4pt,justify:false)
    grid(columns:(34mm,1fr),column-gutter:8pt,align:(left+top,right+top),
      if has(logo){move(dx:-20pt,uimage(logo,"Óbudai Egyetem emblémája"))}else{[]},
      move(dx:30pt,[#school #linebreak() #faculty]))
  }
  let front-background=if has(emblem){
    align(center+horizon,uimage(emblem,"Óbudai Egyetem címere"))
  }else{none}
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:latin-serif,lang:"hu",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  set page(paper:"a4",margin:(top:40mm,bottom:25mm,left:35mm,right:25mm),numbering:none,header:front-header,header-ascent:62pt,background:front-background)
  let linebox(body,size:12pt,weight:"regular",font:latin-serif,where:center)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(where,text(font:font,size:size,weight:weight,body))
  })
  // The official cover uses 20 pt and 18 pt sans serif and aligned two-column data.
  v(201pt)
  linebox(upper(degree),size:20pt,font:latin-sans)
  v(86pt)
  {
    set text(hyphenate:false)
    linebox(upper(meta.title),size:18pt,font:latin-sans)
  }
  v(1fr)
  {
    set text(font:latin-sans,size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    grid(columns:(48mm,1fr),column-gutter:12mm,row-gutter:7pt,align:left+top,
      strong([ÓE BGK]),if has(author){[Hallgató neve: #strong(author)]}else{[Hallgató neve: –]},
      strong([A beadás éve: #p("year")]),if named{[Hallgató törzskönyvi száma: #if has(p("registration")){strong(p("registration"))}else{[–]}]}else{[]})
  }
  v(40pt)
  pagebreak()
  if named and has(s("assignment")){
    linebox([#upper(degree) FELADATLAP],font:latin-sans)
    v(32pt)
    s("assignment")
    pagebreak()
  }
  if named{
    {
      set text(font:latin-sans,size:12pt)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
      v(22pt)
      linebox([HALLGATÓI NYILATKOZAT],font:latin-sans)
      v(43pt)
      if has(s("declaration")){s("declaration")}else{
        [Alulírott #if has(author){strong(author)}else{[–]} (#if has(p("neptun")){p("neptun")}else{[–]}) hallgató kijelentem, hogy a #lower(degree) saját munkám eredménye, valamint a felhasznált szakirodalmat és eszközöket azonosíthatóan közöltem. Az elkészült #degree-in található eredményeket az egyetem és a feladatot kiíró intézmény saját céljára térítés nélkül felhasználhatja, a titkosításra vonatkozó esetleges megkötések mellett.]
        parbreak()
        v(6pt)
        strong([Nyilatkozat a mesterséges intelligencia (MI) használatáról])
        parbreak()
        let tick(on)=box(width:9pt,height:9pt,stroke:.7pt,align(center+horizon,if on{[✓]}else{[]}))
        v(6pt)
        [#tick(p("ai_use")=="no") A szakdolgozat elkészítéséhez MI-eszközt nem használtam.]
        parbreak()
        v(6pt)
        [#tick(p("ai_use")=="yes") A szakdolgozat elkészítéséhez MI-eszközt használtam.]
        parbreak()
        v(6pt)
        [A használatot a szövegben jelöltem, az eszközöket a „Használt mesterséges intelligencia eszközök” jegyzékben felsoroltam.]
        parbreak()
        [A #degree-for a MI használatától függetlenül teljes felelősséget vállalok. Az MI által előállított tartalmakat ellenőriztem, a promptokat és a köztes változatokat megőrzöm, és kérésre bemutatom.]
      }
      v(1fr)
      block(width:100%,align(left,text(size:11pt,[Budapest, #if has(p("submission_date")){p("submission_date")}else{[–]}])))
      v(48pt)
      block(width:100%,align(right,block(width:50mm,align(center,[#line(length:45mm,stroke:.5pt) #linebreak() #text(font:latin-serif,size:11pt)[hallgató aláírása]]))))
      v(78pt)
    }
    pagebreak()
  }
  // Contents counts as the first page and its number is not printed.
  counter(page).update(1)
  set heading(numbering:"1.1.1.",supplement:[fejezet])
  show heading:set text(font:latin-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set align(left)
  show heading:set block(sticky:true,above:lead+6pt,below:lead+6pt)
  show heading.where(level:1):set text(size:14pt,weight:"regular")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead+18pt)
  show heading.where(level:4):set heading(numbering:none,outlined:false)
  show heading.where(level:5):set heading(numbering:none,outlined:false)
  let front(title,body,listed:true,newpage:true,owned-heading:false)={
    let slot-nodes=if owned-heading{if body.has("children"){body.children}else{(body,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{body}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}

    if newpage{pagebreak(weak:true)}else{v(lead+6pt)}
    if title==[BEVEZETÉS]{v(29pt)}
    if owned-root==none{heading(numbering:none,outlined:listed,upper(title))}else{{set heading(numbering:none,outlined:listed);slot-nodes.at(owned-root)}}
    remaining-slot
  }
  {
    show outline.entry.where(level:1):it=>upper(it)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(numbering:none,outlined:false)[TARTALOMJEGYZÉK]
    v(29pt)
    outline(title:none,depth:3,indent:14pt)
  }
  pagebreak(weak:true)
  set page(header:context align(center,text(size:11pt,counter(page).display("1"))),header-ascent:56.7pt,background:none,numbering:"1",footer:none)
  // Hungarian object labels follow the numeral.
  show figure.where(kind:image):set figure(supplement:[ábra],numbering:"1.")
  show figure.where(kind:table):set figure(supplement:[táblázat],numbering:"1.")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,above:0pt,below:0pt,{
    set text(size:11pt,style:"italic")
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    align(center,[#if it.numbering!=none{it.counter.display(it.numbering);[ #it.supplement: ]}#it.body])
  })
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:none)
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==none{
      link(it.target,e.body)
    }else if e!=none and e.func()==figure and e.numbering!=none and e.kind in (image,table){
      let n=numbering(e.numbering,..counter(figure.where(kind:e.kind)).at(e.location()))
      link(it.target,[#n #e.supplement])
    }else{it}
  }
  if has(s("introduction")){front([BEVEZETÉS],s("introduction"),owned-heading:true)}
  counter(heading).update(0)
  {
    show heading.where(level:1,numbering:"1.1.1."):h=>{
      pagebreak(weak:true)
      counter(math.equation).update(0)
      upper(h)
    }
    s("body")
  }
  if has(s("abstract")){front([ÖSSZEFOGLALÁS],s("abstract"))}
  if has(s("abstract-en")){front([SUMMARY],{set text(lang:"en");s("abstract-en")})}
  if has(s("bibliography")) or has(s("bib_manual")){
    front([HIVATKOZÁSJEGYZÉK],render-bib(s("bibliography"),size:12pt,leading:lead,hanging-indent:14pt),newpage:false)
  }
  if named and has(s("ai-tools")){front([HASZNÁLT MESTERSÉGESINTELLIGENCIA-ESZKÖZÖK],s("ai-tools"))}
  let figsel=selector(figure.where(kind:image,outlined:true)).before(<obuda-appendices>)
  let tabsel=selector(figure.where(kind:table)).before(<obuda-appendices>)
  let listing(title,target)=context{
    if query(target).len()>0{
      front(title,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        show outline.entry:e=>{
          let f=e.element
          let n=numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))
          link(f.location(),e.indented([#n #f.supplement:], [#e.body() #box(width:1fr,e.fill) #e.page()]))
        }
        outline(title:none,target:target)
      },newpage:false)
    }
  }
  pagebreak(weak:true)
  listing([ÁBRAJEGYZÉK],figsel)
  listing([TÁBLÁZATJEGYZÉK],tabsel)
  if has(s("abbreviations")){front([RÖVIDÍTÉSJEGYZÉK],s("abbreviations"),newpage:false)}
  [#metadata(none) <obuda-appendices>]
  if has(s("appendix")){
    front([MELLÉKLETEK],{
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[melléklet])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)],supplement:none)
      show heading.where(level:1,numbering:"A.1"):h=>{counter(math.equation).update(0);h}
      s("appendix")
    },newpage:false)
  }
}
