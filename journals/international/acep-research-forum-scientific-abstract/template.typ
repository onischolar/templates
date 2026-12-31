#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:7pt,first-line-indent:0pt,justify:false)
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
  let notice(c)=block(width:100%,above:6pt,below:6pt,text(size:11pt,style:"italic",c))
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  if authors.len()>0{
    block(width:100%,below:7pt,authors.map(a=>{
      let u=unit(a)
      [#a.name#if u.len()>0{[ (#u.join(", "))]}]
    }).join(", "))
    for a in authors.filter(a=>has(a.at("email",default:""))){
      block(width:100%,text(size:11pt,[#a.name: #link("mailto:"+a.email,a.email)]))
    }
  }
  notice[Draft for the online ACEP Research Forum submission. Title, abstract text and table text together: 3,500 characters excluding spaces; title up to 100 characters. Use up to ten authors unless an exception applies. Identify authors and institutions only in the separate portal fields.]
  if has(s("objectives")) or has(s("methods")) or has(s("results")) or has(s("conclusion")) or has(s("abstract")) or has(s("body")){
    heading[Abstract text]
  }
  section("objectives",[Objectives])
  section("methods",[Methods])
  section("results",[Results/Findings])
  section("conclusion",[Conclusion])
  if has(s("abstract")) or has(s("body")){
    if has(s("abstract")){s("abstract");parbreak()}
    if has(s("body")){s("body");parbreak()}
  }
  if has(s("figures")){heading[Figures (checking copy)];s("figures")}
  if has(s("tables")){heading[Tables (checking copy)];s("tables")}
  if named{section("ethics",[Ethics approval (portal information)])}
  else{section("ethics-blind",[Ethics approval (blinded)])}
  let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
  if has(disclosure){heading[Author disclosures];disclosure;parbreak()}
  section("ai-disclosure",[AI tool-use disclosure (portal information)])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References (checking copy)]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:4pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  if named{
    section("funding",[Funding (checking copy)])
    section("acknowledgements",[Acknowledgements (checking copy)])
  }
  if has(g("category")) or has(g("category_second")) or has(g("category_third")) or (named and has(g("presenter"))) or meta.keywords_list.len()>0{
    heading[Submission details]
    field([Primary category:],g("category"))
    field([Additional category 1:],g("category_second"))
    field([Additional category 2:],g("category_third"))
    if named{field([Presenting author:],g("presenter"))}
    if meta.keywords_list.len()>0{field([Keywords (checking copy):],meta.keywords_list.join("; "))}
  }
  if has(s("appendix")){
    heading[Appendix (checking copy)]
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
        set heading(numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")},supplement:"Appendix")
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([Appendix #letter. #h.body]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  section("supplementary",[Supplementary material (checking copy)])
}
