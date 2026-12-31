#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1.")
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true) and mode in ("manuscript","revised","complete")
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,[
    #if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak()}
    #emph(it.body)
  ]))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:6pt)
  show footnote.entry:e=>context{
    if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and not query(<export-table-note>).any(m=>m.value==e.note.location()){e}
  }
  let find-notes(c)={
    if c==none{return ()}
    if c.func()==footnote{return (c,)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(find-notes).flatten()
  }
  let note-mark(n)=numbering("a",n)
  let table-body(body,after:none)={
    let entries=find-notes(body)
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context [#metadata(f.location())<export-table-note>#super(note-mark(counter("export-table-note").get().first()))]
      }
      body
    }
    if after!=none{after}
    for (i,f) in entries.enumerate(){block(width:100%,above:4pt,[#super(note-mark(i+1)) #f.body])}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let required(t,k)={
    heading(numbering:none,t)
    if present(k){s(k);parbreak()}
  }
  let title(t:meta.title)=if has(t){block(width:100%,below:12pt,sticky:true,align(center,strong(text(size:14pt,t))))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    for a in people{
      let details=("credentials","degrees","position","department","location").map(k=>a.at(k,default:"")).filter(has)+aff(a)
      let contact=("address","email","orcid","note").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,sticky:true,[
        #strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author)]}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
        #if (details+contact).len()>0{[ — #(details+contact).join("; ")]}
      ])
    }
    if present("contact-details"){block([#strong[Contact details:] #s("contact-details")])}
  }
  let abstract()={
    heading(numbering:none)[Abstract]
    if present("abstract"){s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let fields=(("ethics","Research ethics","ethics_status","Not applicable."),("consent","Informed consent","consent_status","Not applicable."),("author-contributions","Author contributions","",""),("ai-declaration","Use of Large Language Models, AI and Machine Learning Tools","ai_status","None declared."),("conflicts","Conflict of interest","conflict_status","Authors state no conflict of interest."),("funding","Research funding","funding_status","Authors state no funding involved."),("data-availability","Data availability","",""))
  let decls()=if named{
    heading(numbering:none)[Ethical and Legal Declarations]
    let rows=if present("acknowledgements"){(strong[Acknowledgments],s("acknowledgements"))}else{()}
    for (k,lab,status,none-text) in fields{
      rows+=(strong(lab),if present(k){s(k)}else if status!="" and g(status)=="none"{none-text}else{[]})
    }
    {
      set text(font:latin-sans,size:12pt)
      set par.line(numbering:none)
      set par(first-line-indent:0pt,leading:3pt,spacing:4pt,justify:false)
      table(columns:(28%,72%),stroke:.5pt,inset:6pt,align:left+top,table.header(strong[STATEMENT],strong[TEXT]),..rows)
    }
  }
  let cover()=if named{
    title(t:[Cover Letter])
    title()
    if has(g("article_type")){block([#strong[Article type:] #g("article_type")])}
    if has(g("running_title")){block([#strong[Short title:] #g("running_title")])}
    identity()
    block([#strong[Submission status:] #g("cover_status",d:"New") #if has(g("prior_manuscript_id")){[ (#g("prior_manuscript_id"))]}])
    if has(g("file_count")){block([#strong[Number of files:] #g("file_count")])}
    if present("cover-letter"){s("cover-letter");parbreak()}
    if g("submission_warranty",d:false){[This manuscript and substantially similar work have not been published previously and are not under simultaneous consideration by another journal.];parbreak()}
    section("Response to reviewers","response-to-reviewers")
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  let main-text()={
    if present("body"){s("body")}
    s("figures");s("tables")
    appendix()
  }
  let capture(body, source-only:false, tables:true, images:true, keep:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let caption-title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let explicit=f.at("alt",default:none)
        let descriptions=actual-alt(original,caption-title)+(if has(explicit) and explicit not in ("Table","Figure",number-text(caption-title)){(explicit,)}else{()})
        let seq=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,seq:seq,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if keep{f}
          else if f.kind==table{block(width:100%,above:6pt,below:6pt,[\[Insert table #n here\]])}
          else{block(width:100%,above:6pt,below:6pt,[\[Insert Figure #n here\]])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,seq:0,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,[\[INSERT TABLE HERE\]])}
      }
      if source-only{
        set heading(outlined:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote.entry:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, legends:false, content-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if not content-only or i>0{pagebreak(weak:true)}
      let label=if r.n!=none{[#r.supplement #r.n]}else{[Table]}
      if legends{
        heading(numbering:none,label)
        if has(r.title){r.title;parbreak()}
        if r.translated!=none{r.translated}
        if kind==image and r.note!=none{r.note}
      }else if kind==table{
        block(width:100%,below:8pt,sticky:true,strong(label))
        if content-only and has(r.title){block(width:100%,below:6pt,r.title)}
        table-body(r.body)
        if not legends and r.note!=none{r.note}
      }else{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          if content-only{table-body(oni-figure(r.body,kind:image,caption:r.title))}
          else{block(width:100%,below:6pt,sticky:true,strong(label));table-body(r.body)}
        }
      }
    }
  }
  if mode=="declarations"{title();decls()}
  else if mode=="cover-letter"{cover()}
  else if mode=="supplement"{
    title();heading(numbering:none)[Supporting Information]
    if present("supplement"){s("supplement");refs()}
  }else if mode=="figures"{
    capture(main-text(),source-only:true,images:true,tables:false)
    deferred(image,content-only:true)
  }else if mode=="tables"{
    capture(main-text(),source-only:true,tables:true,images:false)
    deferred(table,content-only:true)
  }else{
    title()
    if has(g("article_type")){block([#strong[Article type:] #g("article_type")])}
    if has(g("running_title")){block([#strong[Running title:] #g("running_title")])}
    if named{identity()}
    abstract()
    capture(main-text(),tables:true,images:true)
    section("Abbreviations","abbreviations")
    section("Notes","notes")
    if named and mode=="complete"{decls()}
    else if named and fields.any(pair=>present(pair.first())) or (named and present("acknowledgements")){
      notice([Ethical and legal declarations are supplied in the separate declaration file.])
    }
    refs()
    deferred(image,legends:true)
    section("Figure legends","figure-legends")
    deferred(table,legends:true)
    section("Table captions","table-captions")
    deferred(table)
    if mode!="revised"{deferred(image)}
    else{context{if query(<submission-art>).any(m=>m.value.kind==image){notice([Figures are supplied separately as high-resolution artwork.])}}}
    if present("supporting-information"){section("Supporting Information","supporting-information")}
    if present("supplement"){
      if mode=="complete"{section("Supplementary material","supplement")}
      else{notice([Supporting material is supplied in a separate file.])}
    }
    if named and mode=="complete" and (present("cover-letter") or present("response-to-reviewers")){pagebreak(weak:true);cover()}
    else if named and (present("cover-letter") or present("response-to-reviewers")){notice([Cover letter and reviewer response are supplied separately.])}
  }
}
