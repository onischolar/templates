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
  notice([ECR research abstract — English (British spelling), body maximum 280 words and normally no more than nine authors. Use the four required structured sections. Do not include references, acknowledgements, graphics, tables or figures in the submitted body. Poster images may be uploaded separately (up to ten).])
  
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  if authors.len()>9{notice([ECR allows nine listed authors; clinical trials may use a group name for additional authors.])}
  if named{field([Presenting author:],g("presenter"))}
  field([Topic:],g("session"))
  field([Presentation format:],g("presentation"))
  heading[Purpose or Learning Objective]
  if has(s("abstract")){s("abstract");parbreak()}
  if has(s("introduction")){s("introduction");parbreak()}
  section("methods",[Methods or Background])
  section("results",[Results or Findings])
  section("conclusion",[Conclusion])
  heading[Limitations]
  if has(s("limitations")){s("limitations")}else{notice([Not provided.])}
  heading[Funding for this study]
  if named and has(s("funding")){s("funding")}else{notice([Not provided in this copy.])}
  heading[Ethics committee approval]
  let ethics=if named{s("ethics")}else{s("ethics-blind")}
  if has(ethics){ethics}else{notice([Not provided.])}
  heading[Conflict of interest]
  let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
  if has(disclosure){disclosure}else{notice([Not provided.])}
  if has(g("area")) or has(g("technique")) or has(g("procedure")) or has(g("focus")) or has(g("ai_declaration")) or meta.keywords_list.len()>0{
    heading[Form and checking details]
    field([Area of Interest:],g("area"))
    field([Imaging Technique:],g("technique"))
    field([Procedure:],g("procedure"))
    field([Special Focus:],g("focus"))
    field([AI assistance:],g("ai_declaration"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  if has(s("body")){heading[Additional abstract drafting material];notice([This material remains outside the abstract for checking. Keep only eligible text within the online abstract limit.]);s("body")}
  if has(s("figures")){heading[Images];notice([The online form uses the structured text fields. Images are retained here for checking.]);s("figures")}
  if has(s("tables")){heading[Table checking material];notice([There is no separate table field in the online abstract form. The tables remain here for checking.]);s("tables")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References (checking copy)]
    notice([The public abstract instructions do not specify a separate reference-list field. This list is retained for checking; include necessary citations within the abstract’s length limit.])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:4pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  if named and has(s("acknowledgements")){
    heading[Additional checking material]
    notice([Acknowledgements and funding are retained as checking material outside the abstract text.])
    section("acknowledgements",[Acknowledgements])
    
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
