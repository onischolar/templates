#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let lead=1.5pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,bottom:25mm,left:25mm,right:20mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:13pt,justify:true)
  let hnum(..ns)={
    let vals=ns.pos()
    if vals.len()==1{str(vals.first())+".0"}else{numbering("1.1",..vals)}
  }
  set heading(numbering:hnum)
  show heading:set text(size:10pt,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:13pt,below:6pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,if h.numbering==none{upper(h.body)}else{context [#counter(heading).display(h.numbering) #upper(h.body)]})
  let titlecase(c)=if c.func()==text {
    c.text.split(" ").map(word=>word.split("-").map(part=>{
      let letters=part.clusters()
      if letters.len()>0{upper(letters.first())+letters.slice(1).join("")}else{part}
    }).join("-")).join(" ")
  }else{c}
  show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):h=>block(width:100%,sticky:true,if h.numbering==none{titlecase(h.body)}else{context [#counter(heading).display(h.numbering) #titlecase(h.body)]})
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show heading.where(level:6):set text(style:"italic")
  let field(c,v)=if has(v){heading(numbering:none,c);v;parbreak()}
  {
    set par(justify:false,leading:lead,spacing:5pt)
    align(center,{
      block(width:100%,sticky:true,below:12pt,text(size:12pt,top-edge:12pt,weight:"bold",hyphenate:false,upper(meta.title)))
      if named {
        let names=authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
        if names.len()>0{text(size:11pt,style:"italic",weight:"bold",names.join(", "));parbreak()}
        for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
        let emails=authors.enumerate().filter(((i,a))=>has(a.at("email",default:""))).map(((i,a))=>[#a.email#super(str(i+1))])
        if emails.len()>0{[Emails: #emails.join(", ")];parbreak()}
      }
      let dates=(("Received:",g("received_date")),("Revised:",g("revised_date")),("Accepted:",g("accepted_date"))).filter(q=>has(q.last()))
      if dates.len()>0{emph(dates.map(q=>[#q.first() #q.last()]).join("   "))}
    })
  }
  if has(s("abstract")){
    block(width:100%,sticky:true,below:4pt,align(left,emph[ABSTRACT]))
    emph(s("abstract"))
    parbreak()
  }
  let words=meta.at("keywords_list",default:())
  if words.len()>0{[#strong(emph[Keywords:]) #emph(words.join("; "))];parbreak()}
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{5pt}else{0pt},align(center,[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}. #c.body]))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt,spacing:3pt)
  s("body")
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if named{field([ACKNOWLEDGEMENTS],s("acknowledgements"));field([FUNDING],s("funding"))}
  field([CONFLICT OF INTEREST],s(if named{"competing-interests"}else{"competing-interests-blind"}))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[REFERENCES])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:10mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,context [APPENDIX #counter(heading).display(h.numbering) #h.body])
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
  if named{field([BIOGRAPHY],s("biography"))}
}
