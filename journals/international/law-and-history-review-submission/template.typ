#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set par(first-line-indent:0.5in,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  show footnote.entry:none
  let notes-counter=counter("end-notes")
  show footnote:f=>context{
    notes-counter.step()
    context{let n=notes-counter.get().first();[#super(str(n))#metadata((n:n,body:f.body))<end-note>]}
  }
  let notes()=context{
    let entries=query(<end-note>).map(v=>v.value)
    if entries.len()>0 or present("endnotes"){
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#str(e.n). #h(.5in,weak:true)#e.body])}
      s("endnotes")
    }
  }
  let table-body(body,after:none)=context {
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
    if after!=none{after}
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{table-body(oni-figure-layout(p))}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none)[Reference list (working copy)]
      
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,strong(a.name))
      for u in a.at("affiliation_list",default:()){
        if has(u.at("name_en",default:"")){block(u.name_en)}else if has(u.at("name",default:"")){block(u.name)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
      for k in ("department","address","location","email","phone","fax","orcid","present_address","note"){
        if has(a.at(k,default:"")){block(a.at(k))}
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let declarations()={
    if named{

      section("Funding","funding")

      section("Data availability","data-availability")
      section("AI declaration","ai-use")
    }else{

      section("Data availability","data-availability-blind")
      section("AI declaration","ai-use-blind")
    }
  }
  let appendix()=if present("appendix"){section("Appendix","appendix")}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let alt-line(values)={
    let supplied=values.filter(has)
    if supplied.len()>0{block([Alt text: #supplied.join("; ")])}
    if supplied.len()==0 or values.any(v=>not has(v)){block([Alt text: A distinct image description is required.])}
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,strong([〈Insert Table #n here〉])))}
          else{block(width:100%,above:6pt,below:6pt,align(center,strong([〈Insert Figure #n here〉])))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table supplied separately.]))}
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
    
    if captions-only and rows.len()>0{if mode!="captions"{pagebreak(weak:true)};heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{caption;if kind==image{alt-line(r.alt-values)}}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
          table-body(oni-figure(r.body,kind:image,caption:r.title))
        }
        alt-line(r.alt-values)
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let main-text()={s("body");s("figures");s("tables");appendix()}
  let title-block()={
    title()
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let coi()={heading(numbering:none)[Competing interests];if named{s("conflicts")}else{s("conflicts-blind")}}
  if mode=="artwork"{
    title(t:[Images, Tables and Figures])
    capture(main-text(),source-only:true,tables:true,images:true)
    deferred(table)
    pagebreak(weak:true)
    deferred(image,artwork:true)
    table-body(section("Figure captions","figure-legends"))
    table-body(section("Table notes","table-legends"))
  }else if mode=="title"{
    title-block();identity();coi();if named{section("Author note","author-note");section("Acknowledgements","acknowledgements");section("Funding","funding");section("Data availability","data-availability")}
  }else if mode=="abstract"{title();abstract()}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");notes();refs()}
  else{
    title-block()
    if named{identity()}
    if mode=="complete"{coi();abstract()}else if present("abstract"){notice("Abstract is supplied separately.","摘要另交。","摘要另交。")}
    if mode=="complete"{main-text();table-body(section("Figure captions","figure-legends"));table-body(section("Table notes","table-legends"))}else{capture(main-text(),tables:true)}
    notes()
    if named and mode=="complete"{section("Author note","author-note");section("Acknowledgements","acknowledgements")}
    if mode=="complete"{declarations();refs()}
    else{
      if present("author-note") or present("acknowledgements") or present("conflicts"){notice("Author note and declarations are supplied on the separate title page.","作者注及声明在独立题页。","作者註及聲明在獨立題頁。")}
      if present("bibliography") or present("bib_manual"){notice("Citations are in the notes; the reference list is retained in the complete copy.","引文见尾注；文献表保留在完整稿。","引文見尾註；文獻表保留在完整稿。")}
      if present("figure-legends") or present("table-legends"){notice("Captions and table notes accompany the artwork file.","图表题注随图表另交。","圖表題註隨圖表另交。")}
      if not meta.is_blind{section("AI declaration","ai-use")}else{section("AI declaration","ai-use-blind");section("Data availability","data-availability-blind")}
    }
    if present("supplement"){
      if mode=="complete"{section("Supplementary material","supplement")}
      else{notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
    }
  }
}
