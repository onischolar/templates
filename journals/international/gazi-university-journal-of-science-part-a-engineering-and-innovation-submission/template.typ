#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let titlepage=g("export_part",d:"main")=="title"
  set page(paper:"a4",margin:if titlepage{(x:20mm,y:10mm)}else{(left:20mm,right:20mm,top:30mm,bottom:20mm)},numbering:none,header:context if not titlepage and counter(page).get().first()>1{align(right,text(size:9pt,[Page #counter(page).display("1")]))})
  set text(font:latin-serif,size:11pt,top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.65pt,spacing:12.65pt,justify:true)
  let a=if has(s("abstract")) and has(s("abstract-en")) and s("abstract")!=s("abstract-en"){s("abstract")+parbreak()+s("abstract-en")}else if has(s("abstract")){s("abstract")}else{s("abstract-en")}
  let title()=block(width:100%,sticky:true,below:12pt,{
    set par(first-line-indent:0pt,justify:false)
    align(left,text(size:14pt,top-edge:14pt,weight:"bold",hyphenate:false,meta.title))
  })
  let authorinfo()=if authors.len()>0{
    block(width:100%,{
      set par(first-line-indent:0pt,leading:1.65pt,spacing:5pt)
      align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super([\*])}]).join(", "))
      parbreak()
      for (i,o) in orgs.enumerate(){align(center,text(size:10pt,[#super(str(i+1)) #o]));parbreak()}
      let co=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has)
      if co.len()>0{align(center,[\* Corresponding Author e-mail: #co.join("; ")]);parbreak()}
      if authors.any(a=>has(a.at("orcid",default:""))){
        strong[Author ID (ORCID Number)]
        parbreak()
        for a in authors{
          let id=a.at("orcid",default:"")
          if has(id){grid(columns:(1fr,1fr),align:left+top,a.name,link(if id.starts-with("http"){id}else{"https://orcid.org/"+id},id));parbreak()}
        }
      }
    })
  }
  let abstract()=if has(a) or meta.keywords_list.len()>0{
    block(width:100%,above:8pt,below:12pt,{
      set text(size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:1.35pt,spacing:3pt,justify:true)
      grid(columns:(32mm,1fr),column-gutter:4mm,align:left+top,
        {strong[Keywords];parbreak();for k in meta.keywords_list{k;parbreak()}},
        {strong[Abstract];parbreak();if has(a){a}})
    })
  }
  let field(t,x,required:false)=if has(x) or required{
    block(width:100%,sticky:true,above:10pt,below:4pt,strong(t))
    if has(x){x}else{[Not provided.]}
    parbreak()
  }
  title()
  authorinfo()
  abstract()
  if titlepage{return}
  field([Highlights],s("highlights"))
  field([Contribution to the field],s("contribution"))
  set heading(numbering:"1.1.")
  show heading:it=>context block(width:100%,sticky:true,above:14pt,below:5pt,{
    set text(size:11pt,top-edge:11pt,weight:"bold")
    set par(first-line-indent:0pt,justify:false)
    [#if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#if it.level==1{upper(it.body)}else{it.body}]
  })
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#strong([#it.supplement #it.counter.display(it.numbering).]) #it.body]))
  set table(align:left+top,inset:4pt,stroke:none)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  s("body");s("figures");s("tables")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,above:10pt,below:4pt,strong([Appendix #counter(heading).display("A"): #it.body]))
    }
    s("appendix")
  }
  let full=has(s("body"))
  field([AUTHOR CONTRIBUTIONS],if named{s("author-contributions")}else{g("blind_contribution_statement")},required:full)
  field([AI DISCLOSURE],if named{s("ai-disclosure")}else{g("blind_ai_statement")},required:full)
  if named{field([ACKNOWLEDGEMENT],s("acknowledgements"))}
  field([FUNDING],if named{s("funding")}else{g("blind_funding_statement")})
  field([CONFLICT OF INTEREST],if named{s("conflicts-of-interest")}else{g("blind_conflict_statement")},required:full)
  field([ETHICAL APPROVAL],if named{s("ethics")}else{g("blind_ethics_statement")})
  field([DATA AVAILABILITY],if named{s("data-availability")}else{g("blind_data_statement")})
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt,hanging-indent:7mm)}else{s("bib_manual")}
  }
}
