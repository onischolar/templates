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
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(first-line-indent:(amount:10mm,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7)):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
  set figure.caption(position:top,separator:[ – ])
  show figure.caption:set align(left)
  show figure.caption:set text(size:11pt)
  show table:set text(size:11pt)
  set table(stroke:none)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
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
          let mark=("*","†","‡","§","||","¶").at(calc.rem(n - 1,6))*(calc.floor((n - 1)/6)+1)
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
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(left,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true);heading(numbering:none)[References]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
      else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    let corresponding=people.find(a=>a.at("corresponding",default:false))
    if corresponding==none{corresponding=people.find(a=>has(a.at("email",default:"")))}
    if people.len()>0{block(width:100%,align(left,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a==corresponding{super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a==corresponding{
        block(width:100%,[#a.name#if a==corresponding{[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    for (k,label) in (("correspondence_address",[Address:]),("correspondence_phone",[Telephone:]),("correspondence_fax",[Fax:])){if has(g(k)){block([#label #g(k)])}}
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    let parts=(("Objective","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusion"))
    let pt=(("Objetivo","abstract-pt-objective"),("Métodos","abstract-pt-methods"),("Resultados","abstract-pt-results"),("Conclusão","abstract-pt-conclusion"))
    let structured=kind in ("research","review","brief")
    let reg=s(if meta.is_blind{"trial-registration-blind"}else{"trial-registration"})
    if present("abstract") or parts.any(t=>present(t.at(1))) or has(reg){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt,justify:false)
      if structured{if present("abstract"){s("abstract");parbreak()};for (label,k) in parts{if present(k){block(width:100%,[#strong(label): #s(k)])}}}
      else{((s("abstract"),)+parts.map(t=>s(t.at(1)))).filter(has).join([ ]);parbreak()}
      if has(reg){block([Clinical trial registration: #reg])}
    }
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if present("abstract-pt") or pt.any(t=>present(t.at(1))) or has(g("keywords_pt")){
      set text(lang:"pt")
      set par(first-line-indent:0pt,justify:false)
      heading(numbering:none)[Resumo]
      if structured{if present("abstract-pt"){s("abstract-pt");parbreak()};for (label,k) in pt{if present(k){block(width:100%,[#strong(label): #s(k)])}}}
      else{((s("abstract-pt"),)+pt.map(t=>s(t.at(1)))).filter(has).join([ ]);parbreak()}
      if has(g("keywords_pt")){block([*Palavras-chave:* #g("keywords_pt")])}
    }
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
        show selector(text).or(raw,line,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
        show quote:q=>q.body
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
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
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let main-text()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods]))
    let done=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion]))}else{let q=nodes.enumerate().find(p=>p.at(0)>method and p.at(1).func()==heading and p.at(1).depth==1);if q!=none{q.at(0)}}
    let eth()=if ("ethics","consent","ai-declaration").any(k=>has(safe(k))) or present("statistical-methods"){
      if method==none{heading(numbering:none)[Methods]}
      for (label,k) in (([Ethics approval:],"ethics"),([Informed consent:],"consent"),([AI-assisted writing:],"ai-declaration")){if has(safe(k)){block([#strong(label) #safe(k)])}}
      section("Statistical analysis","statistical-methods")
    }
    for (i,e) in nodes.enumerate(){if i==done{eth()};e}
    if done==none{eth()}
    s("figures");s("tables")
  }
  let title-block()={
    title()
    if has(g("short_title")){block([Short title: #g("short_title")])}
    for (k,label) in (("word_count",[Word count:]),("table_count",[Number of tables:]),("figure_count",[Number of figures:]),("literature_review_date",[Last literature review:])){if has(g(k)){block([#label #g(k)])}}
  }
  let title-statements()={
    section("Sources of support","funding")
    if not present("funding") and g("no_funding",d:false){block([No financial support was received for the study.])}
    section("Role of funder","support-role")
    if present("conflicts"){section("Conflict of interest","conflicts")}
    else if g("no_conflicts",d:false){block([Conflict of interest: The authors declare no conflict of interest.])}
    section("Prior thesis or meeting presentation","previous-presentation")
  }
  let author-statements()={
    if present("acknowledgements") or present("funding") or g("no_funding",d:false){
      heading(numbering:none)[Acknowledgments];s("acknowledgements");parbreak()
      if present("funding"){block([Financial support: #s("funding")])}
      else if g("no_funding",d:false){block([No financial support was received for the study.])}
    }
    section("Author contributions","author-contributions")
    section("Individual conflicts of interest","conflict-per-author")
  }
  let front()=if named{identity();title-statements()}
  if mode in ("figures","tables","captions"){
    title(t:if mode=="figures"{[Figures]}else if mode=="tables"{[Tables]}else{[Figure captions]})
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture({main-text();appendix()},source-only:true,tables:mode=="tables",images:mode!="tables")
    artwork(if mode=="tables"{table}else{image},separate:true,captions-only:mode=="captions")
    if mode=="tables"{section("Table captions","table-legends")}else{section("Figure captions","figure-legends")}
  }else if mode=="title"{
    title-block()
    front()
    if present("abbreviations"){footnote([Abbreviations: #s("abbreviations")])}
  }else if mode=="cover"{
    title-block()
    if named{identity();section("Cover Letter","cover-letter")}
  }else if mode=="response"{title(t:[Response to reviewers]);s("reviewer-response")
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement");section("Notes","notes");refs()
  }else{
    title-block()
    if present("abbreviations"){footnote([Abbreviations: #s("abbreviations")])}
    front()
    abstract()
    if mode=="manuscript"{capture(main-text(),tables:false,images:true);capture(appendix(),tables:false,images:true)}else{main-text();appendix()}
    if named{author-statements()}else{section("Funding","funding-blind");section("Competing interests","conflicts-blind");section("Individual conflicts of interest","conflict-per-author-blind")}
    section("Data availability",if meta.is_blind{"data-availability-blind"}else{"data-availability"})
    section("Consent for publication",if meta.is_blind{"consent-publication-blind"}else{"consent-publication"})
    if named{section("Permissions","permissions")}
    section("Notes","notes")
    refs()
    if mode=="manuscript"{context if query(<submission-art>).any(m=>m.value.kind==image) or present("figure-legends"){pagebreak(weak:true);heading(numbering:none)[Figure legends];artwork(image,captions-only:true);s("figure-legends")}}
    else{section("Figure captions","figure-legends")}
    section("Table captions","table-legends")
    if mode=="complete"{
      section("Supplementary material","supplement")
      if named{section("Cover Letter","cover-letter")};section("Response to reviewers","reviewer-response")
    }else{
      if present("supplement"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。") }
      if named and present("cover-letter"){notice("Cover letter is supplied separately.","投稿信另交。","投稿信另交。") }
      if present("reviewer-response"){notice("Response to reviewers is supplied separately.","审稿回复另交。","審稿回覆另交。")}
    }
  }
}
