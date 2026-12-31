#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover","response","declarations")
  let people=if named{meta.authors}else{()}
  set document(title:if mode=="supplement"{[Supplementary Material]}else{meta.title},author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=6pt
  let paragraph-gap=8pt
  set par(first-line-indent:.5in,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  show quote.where(block:true):q=>block(inset:(x:.5in),q.body)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead*2,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:12pt,style:"normal",weight:"regular")
  show heading.where(level:4):set text(style:"normal")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap);if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak()};emph(it.body)}))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:lead)
  show footnote.entry:e=>context{if mode in ("figures","tables","captions") or query(<export-table-note>).any(m=>m.value.loc==e.note.location()){none}else{e}}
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
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,text(size:12pt,weight:"regular",t)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let notes(include-manual:true)=if include-manual{section("Additional notes","notes")}
  let refs()={
    if (mode in ("complete","references") and present("bibliography")) or present("bib_manual"){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      if mode in ("complete","references") and present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(left,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false) and people.filter(v=>v.at("equal_contribution",default:false)).len()>1{super("†")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","note","present_address").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    let eq=people.filter(a=>a.at("equal_contribution",default:false)).map(a=>a.name)
    if eq.len()>1{block([† #eq.join(", ",last:" and ") contributed equally to this work.])}
    block([Short title: #g("short_title")]);block([Article category: #g("article_category")])
    block([Word count: #g("word_count")]);block([Figures: #g("figure_count")]);block([Tables: #g("table_count")]);block([Supplementary material: #g("supplement_status")])
    section("Contact details","contact-details")
    section("Present address","present-address")
    section("Author biography","biography");section("Author note","author-note")

  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];block(width:100%,{set par(first-line-indent:0pt);s("abstract")})}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.map(lower).join("; ")])}
  }
  let appendix()=if present("appendix"){section("Appendix","appendix")}
  let appendices-here()=if present("appendix"){pagebreak(weak:true);appendix()}
  let capture(body, source-only:false, tables:false, images:true)={
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          let mark=if f.kind==table{[[Place Table #n near here]]}else{[[Place Figure #n near here]]}
          block(width:100%,above:6pt,below:6pt,mark)
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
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
      if not captions-only and ((kind==table) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{if has(caption){table-body(caption)};if kind==image and r.alt-values.filter(has).len()>0{block([Alt text: #r.alt-values.filter(has).join("; ")])}}else if kind==table{if has(caption){table-body(caption)};table-body(r.body)}else if artwork{
        if has(caption){table-body(caption)}
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          table-body(oni-figure(r.body,kind:image,caption:none))
        }
      }else{caption}
      if r.translated!=none{table-body(block(r.translated))};if r.note!=none{table-body(block(r.note))}
    }
  }
  let label-text(x)={
    if x.func()==text{x.text}
    else if x.has("children"){x.children.map(label-text).join("")}
    else if x.has("body"){label-text(x.body)}
    else{""}
  }
  let body-with-ai()={
    let key=if named{"ai-methods"}else{"ai-methods-blind"}
    let ethics=if named{("ethics","human-ethics","animal-ethics")}else{("ethics-blind",)}
    let consent=if named{("consent","consent-publication")}else{("consent-blind","consent-publication-blind")}
    let sections=(("Research ethics",ethics.filter(present).map(s).join(parbreak())),("Informed consent",consent.filter(present).map(s).join(parbreak())),("Use of Generative AI in methods",s(key))).filter(v=>has(v.at(1)))
    let material=s("body")
    if sections.len()==0{material;return}
    let parts=if material==none{()}else{material.at("children",default:(material,))}
    let hi=parts.position(p=>p.func()==heading and label-text(p.body).match(regex("(?i)(method|methodology)"))!=none)
    let insert(level)=for (t,v) in sections{heading(level:level,text(t));v;parbreak()}
    if hi==none{material;insert(1)}
    else{
      let depth=parts.at(hi).at("depth",default:1)
      let stop=range(hi+1,parts.len()).find(k=>parts.at(k).func()==heading and parts.at(k).at("depth",default:1)<=depth)
      if stop==none{stop=parts.len()}
      parts.slice(0,stop).join();insert(calc.min(depth+1,4));parts.slice(stop).join()
    }
  }
  let main-text()={body-with-ai();s("figures");s("tables")}
  let declarations()={
    let rows=()
    if named and present("acknowledgements"){rows.push(([Acknowledgments],s("acknowledgements")))}
    rows.push(([Research ethics],if named{(s("ethics"),s("human-ethics"),s("animal-ethics")).filter(has).join(parbreak())}else{s("ethics-blind")}))
    rows.push(([Informed consent],if named{(s("consent"),s("consent-publication")).filter(has).join(parbreak())}else{(s("consent-blind"),s("consent-publication-blind")).filter(has).join(parbreak())}))
    for (t,k,bk) in (("Author contributions","author-contributions","author-contributions-blind"),("Use of Large Language Models, AI and Machine Learning Tools","ai-declaration","ai-declaration-blind"),("Conflict of interest","conflicts","conflicts-blind"),("Research funding","funding","funding-blind"),("Data availability","data-availability","data-availability-blind")){
      rows.push((text(t),s(if named{k}else{bk})))
    }
    if named{for (t,k) in (("Consultant or advisory role","consultant-role"),("Role of sponsor","sponsor-role"),("Employment or leadership","employment-leadership"),("Honorarium","honorarium"),("Patents","patents"),("Other remuneration","other-remuneration"),("Software availability","software-availability"),("Clinical trial registration","clinical-trial-registration")){if present(k){rows.push((text(t),s(k)))}}}
    table(columns:(.34fr,.66fr),align:left+top,inset:6pt,stroke:.5pt,table.header([*STATEMENT*],[*TEXT*]),..rows.flatten().map(v=>if v==none{[]}else{v}))
  }
  if mode=="declarations"{title(t:[Ethical and Legal Declarations]);title();declarations()}
  else if mode=="response"{title(t:[Response to reviewers]);if named{section("Response to reviewers","revision-letter")}}
  else if mode=="references"{refs()}
  else if mode=="captions"{title(t:[Image captions and descriptions]);capture({main-text();appendices-here()},source-only:true,tables:false,images:true);deferred(image,captions-only:true);section("Image captions","figure-legends");section("Table descriptions","table-alt-text")}
  else if mode=="figures"{
    title(t:[Figures]);capture({main-text();appendices-here()},source-only:true,tables:false,images:true)
    deferred(image,artwork:true)
  }else if mode=="tables"{
    title(t:[Tables]);capture({main-text();appendices-here()},source-only:true,tables:true,images:false)
    deferred(table);section("Table captions","table-legends");section("Table descriptions","table-alt-text")
  }else if mode=="supplement"{title(t:[Supporting information]);s("supplement")}
  else if mode=="title"{title();if named{identity()}}
  else if mode=="cover"{title(t:[Cover letter]);title();if named{identity();section("Cover letter","cover-letter");section("Novelty of the manuscript","novelty");section("AI use disclosure","ai-declaration");notes(include-manual:false)}}
  else{
    if named{title();identity();pagebreak(weak:true)}
    title();abstract()
    if mode=="complete"{main-text()}else{capture(main-text(),tables:true,images:true)}
    section("Abbreviations","abbreviations")
    if mode=="complete"{appendices-here()}else{capture(appendices-here(),tables:true,images:true)}
    if not named and mode!="complete"{section("AI use disclosure","ai-declaration-blind")}
    notes()
    if mode=="complete"{heading(numbering:none)[Ethical and Legal Declarations];declarations()}else if named and ("acknowledgements","author-contributions","conflicts","funding","ethics","consent").any(present){notice([Ethical and legal declarations accompany the separate document.])}
    refs()
    if mode!="complete"{deferred(image,captions-only:true);deferred(table)}
    section("Table captions","table-legends");section("Table descriptions","table-alt-text")
    section("Figure captions","figure-legends")
    if mode=="complete"{section("Supporting information","supplement");if named{section("Cover letter","cover-letter");section("Novelty","novelty");section("Response to reviewers","revision-letter");section("Suggested peer reviewers","suggested-reviewers")}}
    else if present("supplement"){notice([Supporting information is supplied separately.])}
  }
}
