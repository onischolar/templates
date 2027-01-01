#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:0.5cm))
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=meta.at("document_part",default:"manuscript")
  let article=meta.at("article_type",default:"article")=="article"
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(first-line-indent:(amount:0.5in,all:false),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading:set par(first-line-indent:0pt)
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(leading:lead,spacing:lead)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(inset:4pt,align:left+top)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(gap:6pt,clearance:12pt)
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=block(width:100%,below:lead,align(center,strong(meta.title)))
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(strong(a.name))
      for u in a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup(){block(u)}
      let city=a.at("location",default:"")
      if has(city){block(city)}
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block(a.orcid)}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if has(meta.at("word_count",default:"")){block([Word count: #meta.word_count])}
    section("Contact details","contact-details")
  }
  let abstract-part()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let title-part()={
    title();identity()
    if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author note","author-note");section("Competing interests","conflicts");section("Author contributions","author-contributions");section("Title note","source-note")}else{section("Title note","source-note-blind")}
  }
  let appendix()=if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[Table #n is supplied after the manuscript. #if p!=none{p.title;if p.translated!=none{linebreak();p.translated};if p.note!=none{linebreak();p.note}}])}
          else{block(width:100%,above:6pt,below:6pt,[Figure #n is supplied separately. #if p!=none{p.title;if p.translated!=none{linebreak();p.translated};if p.note!=none{linebreak();p.note}}])}
        }
      }else if not source-only{f}
    }
    if source-only{
      show image:i=>pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none,supplement:[Figure],alt:i.at("alt",default:none),alt-values:graphic-alt(i)))<submission-art>])
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table is supplied after the manuscript.]))}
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
        show footnote:none
        show footnote.entry:none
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
      if not captions-only and ((kind==table and (i>0 or mode=="manuscript")) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{caption;if kind==image{if r.alt-values.filter(has).len()>0{block([Alt text: #r.alt-values.filter(has).join("; ")])}}}else if kind==table{caption;r.body}else if artwork{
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
  let body()={s("body");s("figures");s("tables");appendix()}
  if mode=="title"{title-part();return}
  let only-art(input)=if has(input){
    for node in input.at("children",default:(input,)){
      let child=node.at("child",default:none)
      if node.func() in (figure,(context none).func()) or (child!=none and child.func()==(context none).func()){node}
    }
  }
  if mode=="figures"{
    {show footnote.entry:none;capture({for k in ("body","figures","appendix"){only-art(s(k))}},source-only:true,tables:false)}
    deferred(image,artwork:true);return
  }
  if mode=="references"{heading(numbering:none)[Saved reference list];s("bib_manual");return}
  if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");return}
  if article and named{title-part();pagebreak(weak:true);title()}
  else{title();if not article{identity();if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author note","author-note");section("Competing interests","conflicts");section("Author contributions","author-contributions");section("Title note","source-note")}}}
  if not named{section("Title note","source-note-blind")}
  abstract-part()
  set heading(numbering:(..n)=>if n.pos().len()<=4{numbering("1.1",..n.pos())}else{none})
  show heading.where(level:5):set heading(numbering:none)
  if mode=="complete"{body()}else{capture(body(),tables:false)}
  section("Figure captions","figure-legends")
  if named{section("Ethics statement","ethics");section("Data availability","data-availability");section("AI use declaration","ai-declaration")}
  else{section("Ethics statement","ethics-blind");section("Data availability","data-availability-blind");section("AI use declaration","ai-declaration-blind")}
  if not named{section("Funding","funding-blind");section("Competing interests","conflicts-blind");section("Author contributions","author-contributions-blind")}
  section("Consent",if named{"consent"}else{"consent-blind"})
  section("Additional notes","notes")
  section("Table legends","table-legends")
  section("Supplementary captions","supplementary-caption")
  if present("bib_manual"){
    if mode=="complete"{heading(numbering:none)[Saved reference list];s("bib_manual")}
    else{[Additional references.#footnote(s("bib_manual"))]}
  }
  if present("supplement"){
    if mode=="complete"{section("Supplementary material","supplement")}
    else{block([Supplementary material is supplied separately.])}
  }
}
