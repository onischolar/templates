#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(x:1in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let revision=g("submission_stage",d:"initial")=="revision"
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Calibri",)+latin-sans,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:revision)
  set par(first-line-indent:0pt,leading:3.87pt,spacing:15.87pt,justify:revision)
  show link:l=>if revision{l}else{l.body}
  set enum(numbering:"1.")
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("A.",n.last())}else if n.len()==2{numbering("I.",n.last())}else if n.len()==3{numbering("1.",n.last())}else if n.len()==4{n.slice(2).map(str).join(".")}
    else if n.len()==5{numbering("a)",n.last())}
  })
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:3.87pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:revision)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:3.87pt,spacing:3.87pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:(10pt * 1.15 * 1.15 - 10pt),spacing:(10pt * 1.15 * 1.15 - 2pt),justify:revision)
  set footnote.entry(gap:8pt,clearance:12pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:3.87pt,spacing:3.87pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(left,text(size:14pt,weight:"bold",meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:3.87pt,spacing:3.87pt)
    let pieces=authors.enumerate().map(((i,a))=>[#emph(a.name)#super(str(i+1))])
    if pieces.len()>0{
      block(width:100%,[#if pieces.len()==1{pieces.first()}else if pieces.len()==2{pieces.join(" & ")}else{pieces.slice(0,pieces.len()-1).join(", ")+[ and ]+pieces.last()}])
    }
    for (i,a) in authors.enumerate(){
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      block(width:100%,[#super(str(i+1)) #units.join("; ")])
      for (label,k) in (("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")){
        let v=a.at(k,default:"")
        if has(v){block(if k=="email"{text(size:10pt,[#v])}else{[#label: #v]})}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if has(g("short_title")){block([Short title: #g("short_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    sect("Contact details","contact-details")
  }
  let front()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let private()=if named{
    sect("Author note","author-note")
    sect("Acknowledgments","acknowledgements")
    sect("Financial support","funding")
    sect("Competing interests","conflicts")
    sect("Author contributions","author-contributions")
    sect("AI use disclosure","ai-disclosure")
    sect("AI use statement","ai-declaration")
    if not revision{sect("Author biography","biography")}
  }
  let public()={
    sect("Ethics statement",if named{"ethics"}else{"ethics-blind"})
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    sect("Data access restrictions",if named{"data-restriction"}else{"data-restriction-blind"})
  }
  let manual()=if available("bib_manual"){
    heading(numbering:none)[Additional references]
    s("bib_manual")
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:true, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((
          kind:f.kind,n:n,body:if p==none{f.body}else{p.body},
          title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},
          note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},
          supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<ajil-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Table #n: INSERT TABLE #n ABOUT HERE\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n: INSERT FIGURE #n ABOUT HERE]))}
        }
      }else if not source-only{f}else{pdf.artifact([])}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<ajil-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Table supplied separately.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        set heading(outlined:false,bookmarked:false)
        show heading:none
        show ref:none
        set math.equation(alt:"Equation")
        show math.equation:e=>pdf.artifact([])
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<ajil-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<ajil-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if kind==table{r.body}else{align(center,r.body)}
      if r.n!=none{
        block(width:100%,text(size:10pt,[#strong[#r.supplement #r.n:] #r.title]))
      }else if r.title!=none{block(width:100%,text(size:10pt,r.title))}
      if kind==image{block(width:100%,text(size:10pt,[#strong[Alt text:] #if has(r.alt) and number-text(r.alt)!=number-text(r.title) and number-text(r.alt)!="Figure"{r.alt}else{[A meaningful image description is needed.]}]))}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }

  let flow(body)=if has(body){
    let ai=if named{s("ai-methods")}else{s("ai-methods-blind")}
    if has(ai){
      let children=body.at("children",default:(body,))
      let j=children.position(x=>x.func()==heading and lower(number-text(x.body)).contains("method"))
      if j==none{body;block([AI use in methods: #ai])}
      else{children.slice(0,j+1).join();block([AI use in methods: #ai]);children.slice(j+1).join()}
    }else{body}
  }
  let main()={flow(s("body"));s("tables");s("figures");if available("appendix"){heading(numbering:none)[Appendix];s("appendix")}}
  let bio-note=revision and named and mode in ("title","manuscript","review-copy") and available("biography")
  set footnote(numbering:n=>str(if bio-note{n - 1}else{n}))
  let titlepage()={title();ident();if bio-note{footnote(numbering:n=>" ",s("biography"))};private();if named{public()}}
  if mode=="title"{titlepage();front()}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}}
  else if mode=="figures" or mode=="tables"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<ajil-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture(main(),source-only:true)
    deferred(if mode=="figures"{image}else{table},break-first:false)
    sect(if mode=="figures"{"Figure legends"}else{"Table legends"},if mode=="figures"{"figure-legends"}else{"table-legends"})
  }
  else if mode=="supplement"{title();sect("Supplementary material","supplement");manual()}
  else{
    if named{titlepage();if not revision and (available("body") or available("abstract")){pagebreak(weak:true)}}
    if not named or not revision{title()}
    front()
    if (available("abstract") or meta.keywords_list.len()>0) and available("body"){pagebreak(weak:true)}
    if mode=="review-copy"{main()}else{capture(main())}
    if available("notes"){block(width:100%,[#strong[Additional explanatory material:] #s("notes")])}
    if not named{public();sect("AI use disclosure","ai-declaration-blind")}
    manual()
    if mode=="review-copy"{
      sect("Figure legends","figure-legends")
      sect("Table legends","table-legends")
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named{sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}
    }else{
      if available("supplement"){block([Supplementary material is supplied separately.])}
      if available("figure-legends"){sect("Figure legends","figure-legends")}
      if available("table-legends"){sect("Table legends","table-legends")}
      if named and available("cover-letter"){block([The cover letter accompanies the submission.])}
    }
  }
}
