#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show selector(heading.where(level:1)).or(heading.where(level:2),heading.where(level:3)):set text(size:12pt,weight:"bold")
  show selector(heading.where(level:1)).or(heading.where(level:2),heading.where(level:3)):set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show selector(heading.where(level:1)).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):it=>strong(emph([#it.body. ]))
  show heading.where(level:5):it=>text(weight:"regular",style:"italic",[#it.body. ])
  set figure(gap:6pt,numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:12pt)
  show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let count()=if has(g("word_count")){block([*Word count:* #g("word_count")])}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,sticky:true,strong(a.name))
      if units.len()>0{block(units.join("; "))}
      for (lab,k) in (("Present address","present_address"),("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Author note","note")){
        if has(a.at(k,default:"")){block([#lab: #a.at(k)])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    count()
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Present address","present-address")
    section("Social media","social-media")
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let declarations()={
    if named{section("Acknowledgements","acknowledgements")}
    for (key,t) in (("conflicts","Disclosure statement"),("ethics","Ethical approval"),("consent-participate","Informed consent"),("consent-publication","Consent for publication"),("data-availability","Data availability statement"),("ai-declaration","Declaration of generative AI use")){
      let val=if named{key}else{key+"-blind"}
      if key=="conflicts" or present(val){heading(numbering:none,t);if present(val){s(val)}else if g("conflict_status")=="none"{[No potential conflict of interest was reported by the author(s).]};parbreak()}
    }
    if named{section("Funding","funding");section("Trial registration","trial-registration");section("Authors’ contributions","author-contributions");section("Author biographies","biography")}
  }
  let main-text()={oni-run-in-headings(s("body"),levels:(4,5));s("figures");s("tables")}
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if not mode in ("tables","figures","legends") or i>0{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:false, images:true, inline:false)={
    
    
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if inline{f}
        else if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,if n==none{if mode=="review-copy"{[Unnumbered table appears at the end.]}else{[Unnumbered table is supplied separately.]}}else{if mode=="review-copy"{[Insert Table #n here — table appears at the end.]}else{[Insert Table #n here — table supplied separately.]}}))}
          else{block(width:100%,above:6pt,below:6pt,align(center,if n==none{if mode=="review-copy"{[Figure artwork appears at the end.]}else{[Figure artwork is supplied separately.]}}else{if mode=="review-copy"{[Insert Figure #n here — artwork appears at the end.]}else{[Insert Figure #n here — artwork is supplied separately.]}}))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,if mode=="review-copy"{[Unnumbered table appears at the end.]}else{[Unnumbered table is supplied separately.]}))}
      ])
      if source-only{
        set heading(bookmarked:false,outlined:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if kind==image and not artwork and rows.len()>0 {if mode!="legends"{pagebreak(weak:true)};heading(numbering:none)[Figure captions]}
    for (i,r) in rows.enumerate(){
      if (kind==table and (i>0 or mode!="tables")) or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;r.body}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{none})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }

  let extra()={section("Supplementary material","supplement");section("Supplementary captions","supplementary-caption")}
  if mode=="title"{title();if named{identity();declarations()}}
  else if mode=="cover"{title(t:[Cover letter]);title();if named{identity();section("Cover letter","cover-letter")}}
  else if mode=="graphical-abstract"{title(t:[Graphical abstract]);set figure(numbering:none,supplement:none);s("graphical-abstract")}
  else if mode=="supplement"{title(t:[Supplementary material]);extra();refs()}
  else if mode in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    if mode!="legends"{title(t:if mode=="tables"{[Separate tables]}else{[Separate artwork]})}
    capture({main-text();appendix()},source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table)}else{deferred(image,artwork:mode=="figures");section("Additional figure captions","figure-legends")}
  }else{
    title()
    if named and people.len()>0{identity();pagebreak(weak:true);title()}
    else if not named{count()}
    abstract()
    capture(main-text(),tables:true)
    declarations()
    refs()
    capture(appendix(),tables:true)
    if mode=="review-copy"{deferred(table);deferred(image,artwork:true);section("Additional figure captions","figure-legends");extra();section("Graphical abstract","graphical-abstract")}
    else{
      deferred(image)
      section("Additional figure captions","figure-legends")
      if present("supplement") or present("supplementary-caption"){block([Supplementary material is supplied separately.])}
      if present("graphical-abstract"){block([The graphical abstract is supplied separately.])}
    }
    if mode=="review-copy" and named{section("Cover letter","cover-letter")}
    else if named and present("cover-letter"){block([The cover letter accompanies the submission.])}
  }
}
