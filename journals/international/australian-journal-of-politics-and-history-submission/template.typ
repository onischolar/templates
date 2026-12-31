#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let endnotes=g("notes_position",d:"endnotes")=="endnotes"
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote:f=>if not endnotes or f.numbering!="1"{f}else{
    counter("ajph-note").step()
    context{let n=counter("ajph-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<ajph-note>]}
  }
  set footnote.entry(separator:if endnotes{none}else{line(length:2in,stroke:.5pt)},clearance:4pt,gap:2pt,indent:0pt)
  show footnote.entry:e=>if not endnotes or e.note.numbering!="1"{e}
  let section(t,k)=if present(k){heading(t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,align(center,strong(meta.title)))}
  let declarations()=if named{
    for (label,key) in (("Acknowledgements","acknowledgements"),("Funding","funding"),("Ethics","ethics"),("Conflicts of interest","conflicts"),("Data availability","data-availability"),("Author contributions","author-contributions"),("AI disclosure","ai-use")){section(label,key)}
  }else{
    section("Ethics","anonymous-ethics")
    section("Data availability","anonymous-data-availability")
    section("AI disclosure","anonymous-ai-use")
  }
  let identity()=if named{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    for a in people{
      block(width:100%,align(center,[
        #strong(a.name)
        #if has(a.at("present_address",default:"")){footnote(numbering:n=>"*",[Present address: #a.present_address])}
      ]))
      for u in a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.name}).filter(has).dedup(){block(width:100%,align(center,u))}
      for field in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){if has(field){block(width:100%,align(center,field))}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let notes()=context{
    let entries=query(selector(<ajph-note>).before(here()))
    if entries.len()>0 or present("notes"){
      heading[Notes]
      for e in entries{block(width:100%,[#super(str(e.value.n)) #e.value.body])}
      s("notes")
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=if material.func()==[].func(){material.children}else{(material,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let n=calc.max(1,starts.len())
    let prefix=if starts.len()>0{pieces.slice(0,starts.first())}else{()}
    for i in range(n){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let payload=if starts.len()>0{pieces.slice(starts.at(i)+1,starts.at(i+1,default:pieces.len()))}else{pieces}
      if i==0{prefix.join()}
      if starts.len()>0{
        let old=pieces.at(starts.at(i))
        let label=old.at("label",default:none)
        let h=heading(level:1,numbering:_=>[Appendix #letter],supplement:[Appendix],old.body)
        if label==none{h}else{[#h#label]}
      }else{heading[Appendix A]}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:k=>[#letter#k])
        set math.equation(numbering:k=>[(#letter#k)])
        payload.join()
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
  let capture(body, source-only:false, tables:false, images:true, embed:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only and embed{f}
        else if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[Table #n placed here. #if p!=none{p.title;if p.translated!=none{linebreak();p.translated};if p.note!=none{linebreak();p.note}}])}
          else{block(width:100%,above:6pt,below:6pt,[Figure #n is supplied separately. #if p!=none{p.title;if p.translated!=none{linebreak();p.translated};if p.note!=none{linebreak();p.note}}]);let alts=descriptions.filter(has);if alts.len()>0{block([Alt text: #alts.join("; ")])}}
        }
      }else if not source-only{f}
    }
    if source-only{
      show image:i=>pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none,supplement:[Figure],alt:i.at("alt",default:none),alt-values:graphic-alt(i)))<submission-art>])
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only and not embed{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table supplied separately.]))}
      }
      if source-only{
        set heading(outlined:false,bookmarked:false)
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
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{caption;if kind==image{if r.alt-values.filter(has).len()>0{block([Alt text: #r.alt-values.filter(has).join("; ")])}}}else if kind==table{caption;{show footnote:f=>[#super("*") #f.body];r.body}}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          if r.n==none{r.body}else{oni-figure(r.body,kind:image,caption:r.title)}
        }
        if r.alt-values.filter(has).len()>0{block([Alt text: #r.alt-values.filter(has).join("; ")])}
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let body()={s("body");s("figures");s("tables")}
  if mode=="title"{title();identity();declarations();return}
  if mode in ("figures","tables"){
    set footnote.entry(separator:none,clearance:0pt,gap:0pt)
    show footnote.entry:none
    capture(body(),source-only:true,tables:mode=="tables",images:mode=="figures")
    deferred(if mode=="figures"{image}else{table},artwork:mode=="figures")
    return
  }
  if mode=="supplement"{
    title()
    appendix()
    section("Supplementary material","supplement")
    notes()
    refs()
    return
  }
  title()
  identity()
  section("Abstract","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  if mode=="complete"{body()}else{
    capture(body(),tables:mode=="revised",embed:mode=="main")
  }
  declarations()
  if mode=="complete"{
    appendix()
    section("Supplementary material","supplement")
  }else{
    if present("appendix"){block([Appendices are submitted separately.])}
    if present("supplement"){block([Supplementary material is submitted separately.])}
  }
  notes()
  refs()
  if mode!="complete"{deferred(image,captions-only:true)}
  section("Figure legends","figure-legends")
}
