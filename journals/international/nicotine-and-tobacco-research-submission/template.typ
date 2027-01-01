#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"initial")
  let named=not meta.is_blind and mode in ("initial","revision","complete","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead*2,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>block(width:100%,above:lead*2,below:lead,sticky:true,text(size:14pt,weight:"bold",upper(h.body)))
  show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:4):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote:f=>context{pdf.artifact([#metadata(f.location())<inline-body-note>]);[ (#f.body)]}
  show footnote.entry:e=>context if not query(<inline-body-note>).any(m=>m.value==e.note.location()) and not query(<export-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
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
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      p.captions
      table-body(p.body)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{
      oni-figure-layout(p)
      if p.kind==image{let alts=actual-alt(p.body,p.title).filter(has);block(width:100%,[Alt text: #if alts.len()>0{alts.join("; ")}else{[Not provided.]}])}
    }
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(left,strong(t)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let degrees=g("author_degrees").split(regex("\\s*;\\s*"))
    for (i,a) in people.enumerate(){
      block(width:100%,strong([#a.name#if degrees.at(i,default:"")!="" {[, #degrees.at(i)]}]))
      if units(a).len()>0{block(width:100%,units(a).join("; "))}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
    let cs=people.filter(a=>a.at("corresponding",default:false))
    if cs.len()==0{let es=people.filter(a=>has(a.at("email",default:"")));cs=es.slice(0,calc.min(1,es.len()))}
    for a in cs{block([Corresponding author: #a.name]);for (label,v) in (([Email:],a.at("email",default:"")),([Address:],a.at("address",default:""))){if has(v){block([#label #v])}}}
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
    section("Contact details","contact-details")
  }
  let kind=g("article_type",d:"original")
  let article-category()=block((original:[Original Investigation],review:[Review],brief:[Brief Report],commentary:[Commentary],letter:[Letter to the Editor]).at(kind,default:[Original Investigation]))
  let abstract()={
    let fields=(("abstract-introduction",[Introduction:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    if present("abstract") or fields.any(x=>present(x.first())){
      heading(numbering:none)[Abstract]
      s("abstract");parbreak()
      for (k,label) in fields{
        if present(k){
          if kind in ("original","brief"){block(width:100%,[#strong(label) #s(k)])}
          else{s(k);parbreak()}
        }
      }
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.sorted().map(v=>upper(v.slice(0,1))+v.slice(1)).join(", ")])}
    section("Implications","implications")
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}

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
  let replay(all,kind,captions-only:false)={
    let rows=all.filter(r=>r.kind==kind)
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for r in rows{
      if not captions-only{pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{if has(caption){{show footnote:f=>[ (#f.body)];caption}};if kind==image{block(width:100%,[Alt text: #if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else{[Not provided.]}])}}else if kind==table{set footnote.entry(separator:none,clearance:0pt,gap:0pt);if has(caption){{show footnote:f=>[ (#f.body)];caption}};table-body(r.body)}else{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          oni-figure(r.body,kind:image,caption:if mode=="complete"{none}else{r.title})
        }
        if mode in ("revision","complete","figures"){block(width:100%,[Figure #if r.n!=none{r.n}#if named and people.len()>0{[ — #people.map(a=>a.name).join(", ")]}])}
      }
      if r.translated!=none and (mode!="accepted" or captions-only or kind==table){block(r.translated)}
      if r.note!=none and (mode!="accepted" or captions-only or kind==table){block(r.note)}
    }
  }
  let deferred(kind,captions-only:false)=context replay(query(<submission-art>).map(m=>m.value),kind,captions-only:captions-only)
  let bodyflow(x)=if has(x){x}
  let appendices()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:24pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        bodyflow(pieces.slice(start,end).join())
      }
    }
  }
  let main-text()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let first=nodes.position(x=>x.func()==heading and x.depth==1 and x.body in ([Methods],[Materials and Methods],[Materials and methods]))
    let next=if first!=none{let item=nodes.enumerate().find(x=>x.at(0)>first and x.at(1).func()==heading and x.at(1).depth==1);if item!=none{item.at(0)}}else{nodes.position(x=>x.func()==heading and x.depth==1 and x.body in ([Results],[Discussion],[Conclusions]))}
    let method-statements()={if first==none and (present("reporting-statistics") or (named and ("registration","ethics","consent").any(present))){heading[Methods]};section("Statistical reporting","reporting-statistics");if named{section("Protocol registration","registration");section("Ethics approval","ethics");section("Consent","consent")}}
    for (i,x) in nodes.enumerate(){if i==next{method-statements()};x}
    if next==none{method-statements()}
    s("figures");s("tables");appendices()
  }
  let declarations()=if named{
    for (t,k) in (("Funding","funding"),("Declaration of Interests","conflict-of-interest"),("Data Availability","data-availability"),("Code Availability","code-availability"),("Acknowledgments","acknowledgements"),("Author contributions","author-contributions")){section(t,k)}
  }
  let title-page()={article-category();title();identity()}
  if mode=="figures"{title(t:[Figures]);capture(main-text(),source-only:true,tables:false,images:true);deferred(image)}
  else if mode=="cover"{if named{title-page();section("Cover letter","cover-letter")}}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplementary");refs()}
  else{
    title-page();abstract()
    if mode=="revision" or (kind=="letter" and mode!="complete"){capture(main-text(),tables:true,images:true)}
    else if mode=="initial"{capture(main-text(),tables:true,images:false)}
    else{main-text()}
    if kind=="letter" and mode!="complete"{context{if query(<submission-art>).len()>0{notice([Figures and tables are not accepted for letters and are retained in the complete manuscript.])}}}
    declarations();refs()
    if mode in ("initial","revision") and kind!="letter"{
      context{let rows=query(<submission-art>).map(m=>m.value);replay(rows,table);if rows.any(r=>r.kind==image){pagebreak(weak:true);replay(rows,image,captions-only:true)}}
    }
    section("Additional figure legends","figure-legends")
    if mode=="complete"{section("Supplementary material","supplementary");if named{section("Cover letter","cover-letter")}}
    else{if present("supplementary"){notice([Supplementary material is supplied separately.])};if named and present("cover-letter"){notice([Cover letter accompanies the manuscript.])}}
  }
}
