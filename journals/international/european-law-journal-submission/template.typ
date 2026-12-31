#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:1.5em,right:1.5em))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(width:100%,above:24pt,below:lead,sticky:true)
  show quote.where(block:true):set block(above:lead,below:lead)
  set table(align:left+top,inset:4pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show table:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  set footnote(numbering:"1")
  show footnote:f=>{
    counter("elj-note").step()
    context{let n=counter("elj-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<elj-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>[]
  let notes()=context{
    let entries=query(<elj-note>)
    if entries.len()>0 or present("notes"){heading(numbering:none)[Endnotes];for m in entries{block(width:100%,[#super(str(m.value.n)) #m.value.body])};s("notes")}
  }
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,if not present("bib_manual") and slots.at("bib_entries",default:()).len()==1{[Reference]}else{[References]})
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
    }
    section("Legal texts","legal-texts")
    section("Case laws","case-laws")
  }
  let identity()=if named{
    for a in people{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (label,k) in (("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")){
        let v=a.at(k,default:"")
        if has(v){block([#label: #v])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("Contact details","contact-details")
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let statements()={
    if named{for (t,k) in (("Author note","author-note"),("Acknowledgements","acknowledgements"),("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Ethical approval","ethics"),("Data availability","data-availability"),("AI use declaration","ai-declaration"),("Author biography","biography")){section(t,k)}}
    else{for (t,k) in (("Ethical approval","ethics-blind"),("Data availability","data-availability-blind"),("AI use declaration","ai-declaration-blind")){section(t,k)}}
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    set figure(numbering:n=>"A."+str(n))
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    a
  }
  let table-body(body,after:none)=context {
    let start=here()
    counter("elj-table-note").update(0)
    {
      show footnote:f=>{
        counter("elj-table-note").step()
        context{
          let n=counter("elj-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<elj-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context {
      for m in query(selector(<elj-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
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
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true)={
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<elj-art>])
        if not source-only{
          let mark=if f.kind==table{[Table #n (see end of manuscript).]}else{[#f.supplement #n (supplied separately).]}
          block(width:100%,above:6pt,below:6pt,mark)
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<elj-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,[Uncaptioned table is supplied separately.])}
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
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<elj-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<elj-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{if has(caption){table-body(caption)}}else if kind==table{if has(caption){table-body(caption)};table-body(r.body)}else if artwork{
        if has(caption){table-body(caption)}
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          table-body(oni-figure(r.body,kind:image,caption:none))
        }
      }else{caption}
      if r.translated!=none{table-body(block(r.translated))};if r.note!=none{table-body(block(r.note))}
    }
  }

  let main-text()={s("body");s("tables");s("figures")}
  if mode=="title"{title();identity();abstract();statements();notes()}
  else if mode=="figures"{
    title(t:[Figures]);capture({main-text()},source-only:true,tables:false,images:true)
    deferred(image,artwork:true)
    section("Additional figure legends","figure-legends")
  }else if mode=="tables"{
    title(t:[Tables]);capture({main-text()},source-only:true,tables:true,images:false)
    deferred(table)
  }else if mode=="appendix"{title();appendix();notes()}
  else if mode=="supplement"{title(t:[Supporting information]);s("supplement");notes()}
  else{
    title()
    if named{identity()}
    abstract()
    capture(main-text(),tables:true,images:true)
    statements()
    notes()
    refs()
    if mode=="complete"{appendix()}
    else if present("appendix"){notice([Appendices are supplied as a separate file.])}
    deferred(table)
    if mode=="complete"{deferred(image,artwork:true)}
    else{deferred(image,captions-only:true)}
    section("Additional figure legends","figure-legends")
    if mode=="complete"{section("Supporting information","supplement")}
    else if present("supplement"){notice([Supporting information is supplied separately.])}
  }
}
