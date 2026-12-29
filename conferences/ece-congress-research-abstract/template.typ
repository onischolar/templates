#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k,default:"")=meta.at(k,default:default)
  let wordset=(
    "reference":"References",
    "appendix":"Appendix",
    "figure":"Figure",
    "table":"Table",
    "extra":"Additional checking material",
    "supplement":"Supplementary material",
  )
  let t(k)=wordset.at(k)
  let mode=g("document_part",default:"complete")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:if mode=="complete"{authors.map(a=>a.name)}else{()},keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:3.6pt,spacing:7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2).or(heading.where(level:3)):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(below:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:3pt,spacing:4pt,first-line-indent:0pt)
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:11pt,style:"italic",t))
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let units=authors.map(unit).flatten().dedup()
  if mode=="complete" and has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  if mode=="complete" and authors.len()>0{
    block(width:100%,below:7pt,authors.map(a=>{
      let marks=unit(a).map(u=>str(units.position(v=>v==u)+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}]
    }).join(", "))
    for (i,u) in units.enumerate(){block(width:100%,text(size:11pt,[#super(str(i+1)) #u]))}
    for a in authors.filter(a=>has(a.at("email",default:""))){block(width:100%,text(size:11pt,[#a.name: #link("mailto:"+a.email,a.email)]))}
  }
  if mode=="complete"{
    notice[The ECE abstract is written in English (400 words maximum, including tables and references). Select Abstract text to prepare the content for the portal’s blank Word document; enter the title and names in separate portal fields. Figures are not accepted in the abstract.]
    if has(g("focus")){field([Focus area:],g("focus"))}
    if has(g("presentation")){field([Presentation preference:],g("presentation"))}
    if named{field([Presenting author:],g("presenter"))}
  }
  {
    if mode=="abstract-text"{
      show figure.where(kind:image): f => context {
        let parts=oni-parts(f)
        let n=counter(figure.where(kind:image)).at(f.location()).first()
        pdf.artifact([#metadata((number:n, title:if parts==none{none}else{parts.title}))])
        block(width:100%,above:5pt,below:5pt,[Figure #n — not accepted in an ECE abstract. See the complete checking copy.])
      }
      if has(s("abstract")){s("abstract");parbreak()}
      if has(s("body")){s("body");parbreak()}
      s("tables")
      s("figures")
    }else{
      if has(s("abstract")){s("abstract");parbreak()}
      if has(s("body")){s("body");parbreak()}
      s("figures")
      s("tables")
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:4pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  if mode=="complete"{
    let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
    if has(disclosure){heading[Disclosures];disclosure}
    if named{
      section("acknowledgements",[Acknowledgements])
      section("funding",[Funding])
    }
    if meta.keywords_list.len()>0{field([Keywords (checking copy):],meta.keywords_list.join("; "))}
    if has(s("appendix")) or has(s("supplementary")){heading(t("extra"));notice[Additional material is kept in the checking copy; the ECE abstract document has no separate appendix or supplementary section.]}
  if has(s("appendix")){
    let material=s("appendix")
    let nodes=material.at("children",default:(material,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")},supplement:t("appendix"))
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([#t("appendix") #letter. #h.body]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(t("extra"))}
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  section("supplementary",t("supplement"))
  }
}
