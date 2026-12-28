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
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:2.65pt,spacing:7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:11pt,below:5pt,sticky:true)
  show heading.where(level:2).or(heading.where(level:3)):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:10pt)
  show figure.caption.where(position:top):set block(below:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:2pt,spacing:3pt,first-line-indent:0pt)
  let note(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let units=authors.map(unit).flatten().dedup()
  if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  if authors.len()>0{
    block(width:100%,below:7pt,{
      for (i,a) in authors.enumerate(){
        if i>0{if i==authors.len()-1{[ and ]}else{[, ]}}
        a.name
        let marks=unit(a).map(u=>str(units.position(v=>v==u)+1))
        if marks.len()>0{super(marks.join(","))}
      }
    })
    for (i,u) in units.enumerate(){block(width:100%,text(size:10pt,[#super(str(i+1)) #u]))}
    for a in authors.filter(a=>has(a.at("email",default:"")) and a.at("corresponding",default:false)){
      block(width:100%,text(size:10pt,[#a.name: #link("mailto:"+a.email,a.email)]))
    }
  }
  let invited=g("abstract_type",default:"contributed")=="invited"
  if invited{note([APS online invited abstract checking copy — approximately 2,000 characters; the invitee is the sole author in the form. Collaborating researchers can be credited in a footnote.])}
  else{note([APS online contributed abstract checking copy — approximately 1,300 characters; the submission system controls formatting.])}
  if invited and authors.len()>1{note([Only the invitee belongs in the invited author field. All entered authors remain visible here for checking.])}
  note([The system uses its own text editor. Figures, tables and additional material are retained for checking rather than prescribed submission fields.])
  if has(s("abstract")){s("abstract");parbreak()}
  s("body")
  s("tables")
  s("figures")
  if named{section("acknowledgements",[Acknowledgements]);section("funding",[Funding])}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References (checking copy)]
    note([The abstract form has no separate reference-list field in the published rules. Include only essential citations in the text within its limit.])
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:2.65pt,entry-spacing:4pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  if has(g("session")) or has(g("presentation")) or has(g("participation")) or meta.keywords_list.len()>0{
    heading[Form and checking details]
    note([These are checking details outside the character-limited abstract body; use the form fields where available.])
    field([Sorting category:],g("session"))
    field([Presentation preference:],g("presentation"))
    field([Participation:],g("participation"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  if has(s("appendix")) or has(s("supplementary")){heading[Additional checking material];note([APS expects the online abstract field, not a separate appendix. The material below is retained in the checking copy.])}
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
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:11pt,below:5pt,strong([Appendix #letter. #h.body]))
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
