#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics","consent-participate","ai-declaration","transparency"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:context{
    if counter(page).get().first()>1{
      set text(font:("Times New Roman",)+latin-serif,size:10pt)
      let short=g("short_title")
      grid(columns:(1fr,1fr),column-gutter:8pt,if not meta.is_blind{g("running_authors")}else{[]},align(right,short))
    }
  },footer:context{
    set text(font:("Times New Roman",)+latin-serif,size:10pt)
    grid(columns:(1fr,auto),[Glottometrics],counter(page).display())
  })
  let word-line-gap(size, factor)=size*(factor*1.15-1)
  let body-gap=word-line-gap(11pt,1.5)
  let caption-gap=word-line-gap(9pt,1.5)
  let refs-gap=word-line-gap(10pt,1.5)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:body-gap,spacing:body-gap+6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set block(above:24pt,below:6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:body-gap,justify:false)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)


  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(center,{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:caption-gap,spacing:caption-gap)
    if c.numbering!=none{[#c.supplement #context c.counter.display(c.numbering): ]}
    c.body
  }))
  set table(align:center+top,inset:(x:4pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:word-line-gap(9pt,1),spacing:word-line-gap(9pt,1))
  show table.cell.where(y:0):set text(weight:"bold")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:caption-gap,spacing:caption-gap)
  set math.equation(numbering:"(1)",number-align:right)
  let head(t)=heading(numbering:none,t)
  let sect(t,k)=if available(k){head(t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:6pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",size:10pt,t))
  let titlepage()={
    title()
    if named{
      let aff(x)=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let units=authors.map(aff).flatten().dedup()
      block(width:100%,above:6pt,below:6pt,align(center,authors.map(x=>{
        [#x.name#if units.len()>1{super(aff(x).map(u=>str(units.position(y=>y==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("orcid",default:"")){[ (#x.orcid)]}]
      }).join([, ])))
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#if units.len()>1{super(str(i+1))} #u]))}
      let corresponding=authors.filter(x=>x.at("corresponding",default:false))
      if corresponding.len()==0{let a=authors.find(x=>has(x.at("email",default:"")));if a!=none{corresponding=(a,)}}
      for x in corresponding{if has(x.at("email",default:"")){block(width:100%,align(center,[\* Corresponding author’s email: #x.email]))}}
      for x in authors{
        let details=(("Present address",x.at("present_address",default:"")),("Postal address",x.at("address",default:"")),("Telephone",x.at("phone",default:"")))
        if details.any(z=>has(z.last())){block([#x.name: #details.filter(z=>has(z.last())).map(z=>[#z.first(): #z.last()]).join([; ])])}
      }
      if available("author-note"){s("author-note")}
    }
  }

  let has-abstract=available("abstract")
  let abs()=if has-abstract or meta.keywords_list.len()>0{
    block(width:100%,above:18pt,below:6pt,align(center,text(size:10pt,weight:"bold",[ABSTRACT])))
    block(inset:(x:.4in),{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:refs-gap,spacing:refs-gap+6pt,justify:true)
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[Keywords: #meta.keywords_list.join(", ")]}
    })
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    head([References])
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:refs-gap,entry-spacing:refs-gap+6pt,hanging-indent:.3in)}else{s("bib_manual")}
  }
  let bodyflow(x)=if has(x){x}
  let appendix()=if available("appendix"){
    head([Appendix])
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0)
    set figure(numbering:n=>[A#n]);set heading(numbering:none);bodyflow(s("appendix"))
  }
  let declarations()={
    sect("Ethics statement","ethics");sect("Informed consent","consent-participate")
    sect("AI use in research methods","ai-methods")
    sect("Data availability","data-availability")
    sect("AI use disclosure","ai-declaration")
  }

  titlepage();abs()
  if available("body"){bodyflow(s("body"))}
  declarations()
  if named and (available("acknowledgements") or available("funding") or available("author-contributions") or available("conflicts")){
    head([Acknowledgments]);s("acknowledgements");s("funding")
    sect("Author contributions","author-contributions");sect("Competing interests","conflicts")
  }
  s("tables");s("figures");refs();appendix()
  if available("supplement"){sect("Supplementary material","supplement")}
  if available("code"){sect("Source code","code")}
}
