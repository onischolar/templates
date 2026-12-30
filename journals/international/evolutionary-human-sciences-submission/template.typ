#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{.6pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set par(leading:3pt,spacing:3pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let identity()=if named{
    if authors.len()>0{
      block(above:6pt,below:6pt,{
        authors.map(a=>{let ns=units(a).map(u=>str(orgs.position(v=>v==u)+1));[#a.name#if ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]}).join(", ")
      })
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      for a in authors{
        if a.at("corresponding",default:false){block([*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        else if has(a.at("email",default:"")){block([#a.name: #a.email])}
        for (k,label) in (("present_address","Present address"),("orcid","ORCID"),("address","Address"),("note","Author note")){
          if has(a.at(k,default:"")){block([#a.name — #label: #a.at(k)])}
        }
      }
    }
    if has(s("author-note")){block(s("author-note"))}
  }
  let part(k,label)=if has(s(k)){heading(outlined:false,numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let statement(k,label,allow-empty:true)=if has(safe(k)) or allow-empty{
    heading(outlined:false,numbering:none,label)
    if has(safe(k)){safe(k);parbreak()}
  }
  let title-page()={
    title();identity()
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
  }
  let abstract()={
    part("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    part("social-media-summary",[Social media summary])
  }
  let references()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(outlined:false,numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first()).]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    let d=s("appendix")
    let nodes=d.at("children",default:(d,))
    let idx=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];counter(heading).update(1);idx=1}
    for e in nodes{
      if e.func()==heading and e.depth==1{
        idx+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        e
      }else{
        let letter=calc.max(1,idx)
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
        set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
        e
      }
    }
  }
  let supplementary()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    part("supplement",[Supplementary material])
    part("supplementary",[Additional supplementary material])
  }
  let main()={
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<ehs-inline-note>]);[ (#f.body)]}
    set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if g("line_numbers",d:true)
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method-head(e)=e.func()==heading and e.depth==1 and e.body in ([Methods],[METHODS],[Method],[Materials and Methods],[Materials and methods],[Methodology])
    let printed=false
    for e in nodes{
      e
      if method-head(e) and not printed and has(safe("ethics")){heading(level:2,numbering:none,outlined:false)[Ethics approval];safe("ethics");parbreak();printed=true}
    }
    if not printed and has(safe("ethics")){statement("ethics",[Ethics approval],allow-empty:false)}
    if has(s("figures")){part("figures",[Figures])}
    if has(s("tables")){part("tables",[Tables])}
    if has(s("figure-legends")){part("figure-legends",[Figure legends])}
    if has(safe("consent")){statement("consent",[Consent],allow-empty:false)}
    if has(safe("ai-disclosure")){statement("ai-disclosure",[AI disclosure],allow-empty:false)}
    appendix()
  }
  show footnote.entry:e=>context{if not query(<ehs-inline-note>).any(m=>m.value==e.note.location()){e}}
  if mode=="title"{title-page();return}
  if mode=="cover"{title-page();if named{part("cover-letter",[Cover letter])};return}
  if mode=="graphical-abstract"{set page(numbering:none);part("graphical-abstract",[Graphical abstract]);return}
  if mode=="supplement"{title();supplementary();references();return}
  title-page()
  abstract()
  main()
  if has(s("supplement")) or has(s("supplementary")){heading(outlined:false,numbering:none)[Supplementary material];[Supplementary material is supplied separately.];parbreak()}
  if named{statement("acknowledgements",[Acknowledgements]);statement("author-contributions",[Author Contributions])}
  else{statement("acknowledgements",[Acknowledgements],allow-empty:false);statement("author-contributions",[Author Contributions],allow-empty:false)}
  if has(safe("funding")){statement("funding",[Financial Support])}
  else if named{
    heading(outlined:false,numbering:none)[Financial Support]
    if g("no_funding",d:false){[This research received no specific grant from any funding agency, commercial or not-for-profit sectors.]}
  }
  if has(safe("conflicts")){statement("conflicts",[Conflicts of Interest])}
  else {
    heading(outlined:false,numbering:none)[Conflicts of Interest]
    if named and g("no_conflicts",d:false){[The authors declare none.]}
  }
  statement("data-availability",[Research Transparency and Reproducibility],allow-empty:named)
  references()
  if mode=="complete"{
    if has(s("supplement")) or has(s("supplementary")){pagebreak(weak:true);supplementary()}
    if has(s("graphical-abstract")){pagebreak(weak:true);part("graphical-abstract",[Graphical abstract])}
    if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
  }else{
    if has(s("graphical-abstract")){block([Graphical abstract supplied separately as PNG.])}
    if named and has(s("cover-letter")){block([Cover letter supplied separately.])}
  }
}
