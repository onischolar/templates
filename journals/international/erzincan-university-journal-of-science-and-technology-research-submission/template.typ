#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("export_mode",d:"complete")
  let titlepage=mode=="title-page"
  let complete=mode=="complete"
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let primary=if contacts.len()>0{contacts}else if authors.len()>0{(authors.first(),)}else{()}
  let aff(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:1.8pt,spacing:13.8pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:18pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:12pt,style:"italic")
  let field(t,b,required:false,level:2)=if has(b) or required{
    heading(level:level,numbering:none,t)
    if has(b){b;parbreak()}
  }
  let titlepart()={
    block(width:100%,sticky:true,below:12pt,{
      set par(justify:false,first-line-indent:0pt,leading:2.4pt)
      align(center,text(size:16pt,weight:"bold",meta.title))
    })
    if named and authors.len()>0{
      block(width:100%,below:6pt,align(center,authors.map(a=>[#a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}#if a in primary{super[\*]}]).join([, ])))
      for (i,u) in units.enumerate(){block(width:100%,align(center,text(size:10pt,style:"italic",[#super(str(i+1)) #u])))}
      for a in authors{
        if has(a.at("orcid",default:"")){block(width:100%,align(center,text(size:10pt,[#a.name: ORCID #a.orcid])))}
      }
      for a in primary{if has(a.at("email",default:"")){block(width:100%,align(center,text(size:10pt,[\* Corresponding author: #a.email])))}}
      s("correspondence");s("author-note");s("title-note")
    }
  }
  let declarations()=if named and (titlepage or has(s("body")) or ("ethics-statement","author-contributions","competing-interests","funding","data-availability","acknowledgements","consent").any(k=>has(s(k)))){
    heading(numbering:none)[Declarations]
    let required=has(s("body")) or titlepage
    for (t,k) in (([Ethics statement],"ethics-statement"),([Author contributions],"author-contributions"),([Conflict of interest],"competing-interests"),([Funding],"funding"),([Data availability],"data-availability"),([Acknowledgments],"acknowledgements")){
      field(t,s(k),required:required)
    }
    field([Consent],s("consent"))
  }
  let body()={
    set par.line(numbering:if g("line_numbers",d:true){"1"}else{none})
    show figure:set par.line(numbering:none)
    show table:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    s("body");s("tables");s("figures")
    if complete{declarations()}
    else if named and ("ethics-statement","author-contributions","competing-interests","funding","data-availability","acknowledgements","consent").any(k=>has(s(k))){
      block(width:100%,text(style:"italic",[Declarations are included in the Title page export.]))
    }
    let ai=if named{s("ai-disclosure")}else{s("ai-disclosure-blind")}
    if has(ai){if not complete{heading(numbering:none)[Declarations]};field([Use of artificial intelligence],ai)}
    field([Notes],s("notes"))
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:9mm)}else{s("bib_manual")}
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
      show heading.where(level:1):h=>{
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        context block(width:100%,sticky:true,above:18pt,below:6pt,strong([Appendix #counter(heading).display("A") #h.body]))
      }
      s("appendix")
    }
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,below:6pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt)
  set table(align:center+horizon,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt)
  if titlepage{titlepart();declarations()}
  else{
    if has(meta.title){align(right,text(size:10pt,weight:"bold",if g("article_type")=="review"{[REVIEW ARTICLE]}else{[RESEARCH ARTICLE]}))}
    titlepart()
    if has(s("abstract")) or meta.keywords_list.len()>0{
      block(width:100%,above:6pt,below:12pt,{
        set text(size:10pt,top-edge:10pt)
        set par(first-line-indent:0pt,leading:1.5pt,spacing:6pt)
        grid(columns:(39mm,1fr),column-gutter:5mm,align:left+top,{
          strong[ARTICLE INFO]
          if meta.keywords_list.len()>0{parbreak();strong[Keywords:];for k in meta.keywords_list{parbreak();k}}
        },{
          strong[ABSTRACT]
          if has(s("abstract")){parbreak();s("abstract")}
        })
      })
    }
    body()
  }
}
