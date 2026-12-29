#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k,default:"")=meta.at(k,default:default)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:none)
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
  if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  if authors.len()>0{
    block(width:100%,below:7pt,authors.map(a=>{
      let marks=unit(a).map(u=>str(units.position(v=>v==u)+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}]
    }).join(", "))
    for (i,u) in units.enumerate(){block(width:100%,text(size:11pt,[#super(str(i+1)) #u]))}
    for a in authors.filter(a=>has(a.at("email",default:""))){block(width:100%,text(size:11pt,[#a.name: #link("mailto:"+a.email,a.email)]))}
  }
  notice([APTA CSM online abstract — title up to 15 words, text up to 3,125 characters including spaces (excluding authors, institutions and references). For posters supply five to seven relevant references; platform abstracts also require references. Select the applicable report type.])
  
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  let report=g("article_type",default:"research")
  let research=report=="research"
  let case-study=report=="case"
  heading(if research{[Purpose/hypothesis]}else if case-study{[Background and purpose]}else{[Purpose]})
  if has(s("abstract")){s("abstract");parbreak()}
  if has(s("introduction")){s("introduction");parbreak()}
  if research{section("number-of-subjects",[Number of subjects])}
  section("methods",if research{[Materials and methods]}else if case-study{[Case description]}else{[Description]})
  section("results",if research{[Results]}else if case-study{[Outcomes]}else{[Summary of Use]})
  section("conclusion",if research{[Conclusions]}else if case-study{[Discussion]}else{[Importance to members]})
  if research{section("clinical-relevance",[Clinical relevance])}
  else if has(s("number-of-subjects")) or has(s("clinical-relevance")){
    heading[Additional research-report material]
    notice([These two fields apply to Research Report and are retained here for checking.])
    section("number-of-subjects",[Number of subjects])
    section("clinical-relevance",[Clinical relevance])
  }
  heading[Conflict of interest]
  let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
  if has(disclosure){disclosure}else{notice([Not provided.])}
  if has(s("body")){heading[Additional abstract drafting material];notice([This material remains outside the abstract for checking. Keep only eligible text within the online abstract limit.]);s("body")}
  if has(s("figures")){heading[Images];notice([The online form uses the structured text fields. Images are retained here for checking.]);s("figures")}
  if has(s("tables")){heading[Table checking material];notice([There is no separate table field in the online abstract form. The tables remain here for checking.]);s("tables")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References (checking copy)]
    notice([References are provided separately from the abstract text-length limit.])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:4pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading[Additional checking material]
    notice([Acknowledgements and funding are retained as checking material outside the abstract text.])
    section("acknowledgements",[Acknowledgements])
    section("funding",[Funding])
  }
  if has(g("session")) or has(g("article_type")) or has(g("presentation")) or has(g("area")) or (named and has(g("sponsor"))) or meta.keywords_list.len()>0{
    heading[Form and checking details]
    field([Academy or section:],g("session"))
    field([Abstract type:],if report=="case"{[Case Study Report]}else if report=="theory"{[Theory Report]}else if report=="sig"{[Special Interest Group]}else{[Research Report]})
    field([Presentation format:],if g("presentation")=="platform"{[Platform]}else{[Poster]})
    field([Research area:],g("area"))
    if named{field([Sponsor:],g("sponsor"))}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  if has(s("appendix")) or has(s("supplementary")){heading[Additional checking material];notice([There is no separate appendix field in the initial abstract. This material remains in the checking copy.])}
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
        set heading(numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([Appendix #letter. #h.body]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading[Additional material]}
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  section("supplementary",[Supplementary material])
}
