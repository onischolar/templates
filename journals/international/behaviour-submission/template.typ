#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=meta.at("document_part",default:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1.25in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:(amount:0.5in,all:false),leading:lead,spacing:lead,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:6pt) if mode in ("manuscript","complete") and meta.at("line_numbers",default:true)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading:set par(first-line-indent:0pt)
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(leading:lead,spacing:lead)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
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
  let title()={
    if has(meta.title){block(width:100%,below:lead,align(center,text(weight:"regular",meta.title)))}
    if has(meta.at("short_title",default:"")){block([Short title: #meta.short_title])}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let unit(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let units=people.map(unit).flatten().dedup()
    let selected=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    let contacts=if selected.len()==0 and fallback!=none{(fallback,)}else{selected}
    if people.len()>0{
      block(width:100%,people.map(a=>{let marks=unit(a).map(u=>str(units.position(x=>x==u)+1));[#a.name#if marks.len()>0{super(marks.join(","))}#if a in contacts and has(a.at("email",default:"")){footnote[#a.email]}]}).join(", ",last:" & "))
      for (i,u) in units.enumerate(){block([#super(str(i+1)+")") #u])}
      for a in people{let fs=("department","location","address","orcid").map(k=>a.at(k,default:"")).filter(has);if fs.len()>0{block([#a.name: #fs.join(", ")])}}
    }
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Title note","source-note")
  }else{section("Title note","source-note-blind")}
  let summary()={
    section("Summary","abstract")
    if present("abstract-other"){heading(numbering:none,if has(meta.at("summary_language",default:"")){[Summary (#meta.summary_language)]}else{[Additional summary]});s("abstract-other");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let title-part()={title();identity()}
  let submission-info()=if named{
    title();identity()
    section("Cover letter","cover-letter")
    section("Recommended reviewers","recommended-reviewers")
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
          else{block(width:100%,above:6pt,below:6pt,[Fig. #n here.])}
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
    
    if captions-only and rows.len()>0{pagebreak(weak:true);heading(numbering:none,[Figure captions])}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and (i>0 or mode=="manuscript")) or (artwork and (i>0 or mode=="complete"))){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,[Figure #r.n. #if r.title!=none{r.title}])}
      if captions-only{
        caption
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }else if artwork{
        if r.n!=none{block([Figure #r.n])}
        figure(r.body,kind:image,caption:none,numbering:none,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
      }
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
  if mode=="submission-info"{submission-info();return}
  if mode=="supplement"{title();block([Behaviour]);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");s("supplement");section("Supplementary captions","supplementary-caption");return}
  title-part();summary()
  capture(body(),tables:false)
  if named{section("Acknowledgements","acknowledgements")}
  for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Ethics statement","ethics"),("Consent","consent"),("Data availability","data-availability"),("Author contributions","author-contributions"),("AI use declaration","ai-declaration")){
    section(label,if named{k}else{k+"-blind"})
  }
  section("Additional notes","notes")
  if present("bibliography") or present("bib_manual"){heading(numbering:none)[References];if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.3in)}else{s("bib_manual")}}
  deferred(image,captions-only:true)
  section("Additional figure captions","figure-legends")
  section("Table legends","table-legends")
  section("Supplementary captions","supplementary-caption")
  if mode=="complete"{
    deferred(image,artwork:true)
    if present("supplement"){pagebreak(weak:true);section("Supplementary material","supplement")}
    if named and (present("cover-letter") or present("recommended-reviewers")){pagebreak(weak:true);section("Cover letter","cover-letter");section("Recommended reviewers","recommended-reviewers")}
  }else if present("supplement"){block([Supplementary material is supplied separately.])}
}
