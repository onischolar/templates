#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:(amount:.5in,all:false),leading:lead,spacing:lead,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:5),heading.where(level:6)):set block(width:100%,above:lead*2,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:5),heading.where(level:6)):set par(first-line-indent:0pt)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:3).or(heading.where(level:4)):h=>emph([#h.body. ])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:set align(left)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:e=>context{if mode in ("manuscript","complete","figures","tables") or query(<export-table-note>).any(m=>m.value.loc==e.note.location()){none}else{e}}
  show footnote:f=>if mode in ("manuscript","complete"){counter("pop-note").step();context{let n=counter("pop-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<pop-note>]}}else{f}
  let endnotes()=context{
    let entries=query(selector(<pop-note>).before(here())).map(m=>m.value)
    let fields=if named{(("Acknowledgements","acknowledgements"),("Funding","funding"),("Disclosure statement","conflicts"),("Data availability","data-availability"),("Ethical approval","ethics"),("Consent","consent"),("Author contributions","author-contributions"),("AI disclosure","ai-declaration"))}else{(("Disclosure statement","conflicts-blind"),("Data availability","data-availability-blind"),("Ethical approval","ethics-blind"),("Consent","consent-blind"),("AI disclosure","ai-declaration-blind"))}
    if entries.len()>0 or fields.any(x=>present(x.last())) or present("notes"){
      pagebreak(weak:true);heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#e.n. #e.body])}
      let i=entries.len()
      for (label,k) in fields{if present(k){i+=1;block(width:100%,[#i. #label: #s(k)])}}
      s("notes")
    }
  }
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("1",n)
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
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let contact()=if named{
    let cs=people.filter(a=>a.at("corresponding",default:false))
    if cs.len()==0{let es=people.filter(a=>has(a.at("email",default:"")));cs=es.slice(0,calc.min(1,es.len()))}
    for a in cs{
      block(width:100%,[Correspondence: #a.name])
      for v in (a.at("address",default:""),a.at("email",default:"")){if has(v){block(v)}}
    }
    s("contact-details")
  }
  let identity()=if named{
    for a in people{
      block(width:100%,align(center,a.name))
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      if units.len()>0{block(width:100%,align(center,units.join("; ")))}
    }
  }
  let coverpage()={contact();title();identity();if has(g("short_title")){block(width:100%,[Short title: #g("short_title")])}}
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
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
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[\<Insert Table #n here\>])}
          else{block(width:100%,above:6pt,below:6pt,[\<Insert Figure #n here\>])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,[Uncaptioned table follows the references.])}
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
  let replay(all,kind)={
    let rows=all.filter(r=>r.kind==kind)
    for r in rows{
      pagebreak(weak:true)
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#if kind==image{r.supplement}else{[Table]} #r.n. #if r.title!=none{r.title}])}
      if kind==table{
        if has(caption){{show footnote:f=>[ (#f.body)];caption}}
        table-body(r.body)
      }else{
        set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
        show footnote:f=>[ (#f.body)]
        oni-figure(r.body,kind:image,caption:r.title)
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
    }
  }
  let deferred(kind)=context replay(query(<submission-art>).map(m=>m.value),kind)
  let bodyflow(x)=if has(x){oni-run-in-headings(x,levels:(3,4))}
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
  let main-text()={bodyflow(s("body"));s("figures");s("tables");appendices()}
  if mode in ("figures","tables"){
    title(t:if mode=="tables"{[Tables]}else{[Figures]})
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode=="figures")
    if mode=="tables"{deferred(table)}else{deferred(image);section("Figure legends","figure-legends")}
  }else if mode=="title"{if named{coverpage()}else{title()}}
  else if mode=="cover"{if named{coverpage();section("Cover letter","cover-letter")}}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");refs()}
  else{
    if named{coverpage();if present("abstract") or present("body"){pagebreak(weak:true)}}else{title()}
    if present("abstract") or meta.keywords_list.len()>0{abstract();if present("body"){pagebreak(weak:true)}}
    set page(numbering:"1",number-align:bottom+right,header:context if has(g("short_title")){align(right,g("short_title"))})
    counter(page).update(1)
    capture(main-text(),tables:true,images:true)
    endnotes();refs()
    context{
      let rows=query(<submission-art>).map(m=>m.value)
      replay(rows,table)
      replay(rows,image)
      section("Additional figure legends","figure-legends")
    }
    if mode=="complete"{section("Supplementary material","supplement");if named{section("Cover letter","cover-letter")}}
    else{if present("supplement"){notice([Supplementary material is supplied separately.])};if named and present("cover-letter"){notice([Cover letter accompanies the manuscript.])}}
  }
}
