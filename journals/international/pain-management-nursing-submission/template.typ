#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let kind=g("article_type",d:"research")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set par(first-line-indent:(amount:0.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure.caption(position:top,separator:[. ])
  set table(stroke:(x:none,y:.45pt))
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:8.7pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("figures","tables","captions")
  show footnote.entry:e=>context{if mode not in ("figures","tables","captions") and not query(<export-table-note>).any(m=>m.value.loc==e.note.location()){e}}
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
    }else{oni-figure-layout(p)}
  })
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true);heading(numbering:none)[References]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    let research=(("Purpose","abstract-purpose"),("Design","abstract-design"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"),("Clinical Implications","abstract-clinical-implications"))
    let review=(("Objectives","abstract-objectives"),("Design","abstract-design"),("Data sources","abstract-data-sources"),("Review/Analysis methods","abstract-review-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"),("Nursing Practice Implications","abstract-nursing-implications"))
    let consultation=(("Specific clinical issue","abstract-clinical-issue"),("Major practice recommendations based on best evidence","abstract-recommendations"))
    let parts=if kind=="review"{review}else if kind=="consultation"{consultation}else if kind=="other"{()}else{research}
    let all=(research+review+consultation).dedup(key:p=>p.at(1))
    let reg=s(if meta.is_blind{"trial-registration-blind"}else{"trial-registration"})
    if present("abstract") or all.any(p=>present(p.at(1))) or has(reg){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      if present("abstract"){s("abstract");parbreak()}
      for (label,k) in parts{if present(k){block(width:100%,[#strong(label): #s(k)])}}
      for (label,k) in all.filter(p=>not parts.any(q=>p.at(1)==q.at(1))){if present(k){s(k);parbreak()}}
      if has(reg){if kind=="consultation"{reg;parbreak()}else{block(width:100%,[#strong[Clinical trial registration:] #reg])}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){
    pagebreak(weak:true)
    let doc=s("appendix")
    let nodes=doc.fields().at("children",default:(doc,))
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      h
    }
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    if not nodes.any(h=>h.func()==heading and h.fields().at("depth",default:1)==1){heading[Additional material]}
    doc
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(alt:none):set figure(alt:"Description not supplied.")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(v=>has(v))
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:if f.kind==table{(f.at("alt",default:none),).filter(v=>has(v) and v!="Description not supplied." and v!=number-text(if p==none{if f.caption==none{[]}else{f.caption.body}}else{p.title}))}else{descriptions}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(left,[Table #n is supplied separately.]))}
          else{block(width:100%,above:6pt,below:6pt,align(left,[Figure #n is supplied separately.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>if tables{
        pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>#if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table is supplied separately.]))}])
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
        body
      }else{body}
    }else{body}
  }
  let artwork(kind, separate:false,captions-only:false)=context{
    for (i,r) in query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if not captions-only and (not separate or i>0){pagebreak(weak:true)}
      set par(first-line-indent:0pt)
      if r.n!=none{
        block(width:100%,sticky:true,below:8pt,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,sticky:true,below:8pt,emph(r.title))}
      }
      if not captions-only and kind==table{table-body(r.body)}else if not captions-only{
        set figure(numbering:none,alt:if has(r.alt){r.alt}else{"Figure"})
        oni-figure(r.body,kind:image,caption:none)
      }
      r.translated
      r.note
      r.footnotes
    }
  }
  let main-text()={oni-run-in-headings(s("body"),levels:(4,5));s("figures");s("tables")}
  let title-block()=title()
  let author-statements()={
    section("Collaborative author group","group-authorship")
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Author contributions","author-contributions")
    if present("conflicts"){section("Declaration of competing interests","conflicts")}
    else if g("no_conflicts",d:false){heading(numbering:none)[Declaration of competing interests];[No competing interests declared.];parbreak()}
    section("Author information","biography")
  }
  let public-statement(label,k)=section(label,if meta.is_blind{k+"-blind"}else{k})
  let highlights()=if present("highlights"){
    heading(numbering:none)[Highlights]
    let v=s("highlights")
    let nodes=v.at("children",default:(v,))
    if nodes.any(e=>e.func() in (list,enum)){v}
    else{list(..nodes.split(parbreak()).map(a=>a.join()).filter(has))}
  }
  if mode in ("figures","tables","captions"){
    title(t:if mode=="figures"{[Figures]}else if mode=="tables"{[Tables]}else{[Figure captions]})
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture({main-text();appendix()},source-only:true,tables:mode=="tables",images:mode!="tables")
    artwork(if mode=="tables"{table}else{image},separate:true,captions-only:mode=="captions")
    if mode=="tables"{section("Table captions","table-legends")}else{section("Figure captions","figure-legends")}
  }else if mode=="title"{
    title-block()
    if named{identity();author-statements()}
  }else if mode=="cover"{
    title-block()
    if named{identity();section("Cover Letter","cover-letter")}
  }else if mode=="highlights"{
    highlights()
  }else if mode=="graphical"{
    section("Graphical abstract","graphical-abstract")
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement");section("Notes","notes");refs()
  }else{
    title-block()
    if named{
      identity();author-statements()
      if present("body") or present("abstract"){pagebreak(weak:true);title()}
    }
    let ab=abstract()
    ab
    if has(ab) and present("body"){pagebreak(weak:true)}
    if mode=="manuscript"{capture(main-text(),tables:false,images:true);capture(appendix(),tables:false,images:true)}else{main-text();appendix()}
    if named{section("Collaborative author group members","group-members")}else{section("Funding","funding-blind");section("Competing interests","conflicts-blind")}
    section("Abbreviations","abbreviations")
    section("PRISMA statement","prisma-statement")
    public-statement("Data availability","data-availability")
    public-statement("Ethical considerations","ethics")
    public-statement("Consent to participate","consent")
    public-statement("Consent for publication","consent-publication")
    if named{section("Permissions","permissions")}
    public-statement("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process","ai-declaration")
    section("Notes","notes")
    refs()
    if mode=="manuscript"{context if query(<submission-art>).any(m=>m.value.kind==image) or present("figure-legends"){heading(numbering:none)[Figure captions];artwork(image,captions-only:true);s("figure-legends")}}
    else{section("Figure captions","figure-legends")}
    section("Table captions","table-legends")
    if mode=="complete"{
      highlights()
      section("Graphical abstract","graphical-abstract")
      section("Supplementary material","supplement")
      if named{section("Cover Letter","cover-letter")}
    }else{
      if present("highlights"){notice("Highlights are submitted separately.","亮点另交。","亮點另交。") }
      if present("graphical-abstract"){notice("Graphical abstract is submitted separately.","图形摘要另交。","圖形摘要另交。") }
      if present("supplement"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。") }
      if named and present("cover-letter"){notice("Cover letter is supplied separately.","投稿信另交。","投稿信另交。") }
    }
  }
}
