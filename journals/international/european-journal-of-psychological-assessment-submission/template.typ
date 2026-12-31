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
  set page(paper:"a4",margin:if mode=="title"{25mm}else{1in},numbering:if mode=="title"{none}else{"1"},number-align:top+right,header:if mode=="title"{context if counter(page).get().first()==1{if has(g("short_title")){block(width:100%,fill:rgb("#99cc00"),align(right,text(size:12pt,g("short_title"))))}}else{align(right,counter(page).display("1"))}}else{auto})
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
  show figure.caption:c=>if c.kind in (image,table){block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))}else{c}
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
  let article-name()=(
    research:"Original Article",brief:"Brief Report",multistudy:"Multistudy Report",review:"Systematic Review / Meta-analysis",
    registered-first:"Registered Report — Stage 1",registered-second:"Registered Report — Stage 2"
  ).at(kind,default:"Original Article")
  let title-sheet(abstract-too:false)={
    set text(font:latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
    block(width:100%,below:12pt,text(font:("Calibri",)+latin-sans,size:20pt,fill:rgb("#999999"),article-name()))
    if has(meta.title){block(width:100%,below:12pt,text(font:("Calibri",)+latin-sans,size:28pt,meta.title))}
    if has(g("subtitle")){block(width:100%,below:12pt,text(font:("Calibri",)+latin-sans,size:18pt,g("subtitle")))}
    if named{
      let aff(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let units=people.map(aff).flatten().dedup()
      for a in people{block(width:100%,text(font:("Calibri",)+latin-sans,size:14pt,[#a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(v=>v==u)+1)).join(","))}]))}
      for (i,u) in units.enumerate(){block(width:100%,text(font:("Calibri",)+latin-sans,size:12pt,[#super(str(i+1)) #u]))}
      for a in people{
        if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
        if has(a.at("orcid",default:"")){block([ORCID (#a.name): #a.orcid])}
      }
    }
    if mode!="title" and has(g("short_title")){block([Running title: #g("short_title")])}
    if abstract-too and (present("abstract") or meta.keywords_list.len()>0){
      block(width:100%,fill:rgb("#e0e0e0"),{if present("abstract"){block([*Abstract:* #s("abstract")])}
        if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}})
    }
    if named{
      let c=people.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=people.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      if c.len()>1{c=c.slice(0,1)}
      for a in c{block([Correspondence: #a.name]);for k in ("department","address","location","email"){if has(a.at(k,default:"")){block(a.at(k))}}}
      if has(g("correspondence_address")){block(g("correspondence_address"))}
      s("contact-details")
      if abstract-too and present("acknowledgements"){block(above:10pt,text(font:("Arial",)+latin-sans,size:10pt,weight:"bold",[Acknowledgments]));s("acknowledgements")}
      block(above:10pt,text(font:("Arial",)+latin-sans,size:10pt,weight:"bold",[Conflict of Interest]))
      if present("conflicts"){s("conflicts")}else if g("no_conflicts",d:false){[The authors declare no conflict of interest.]}
      if ("ethics","consent","editor-authorship").any(present){block(above:10pt,text(font:("Arial",)+latin-sans,size:10pt,weight:"bold",[Publication Ethics]));for k in ("ethics","consent","editor-authorship"){if present(k){s(k);parbreak()}}}
      if present("author-contributions"){block(above:10pt,text(font:("Arial",)+latin-sans,size:10pt,weight:"bold",[Authorship]));s("author-contributions")}
      block(above:10pt,text(font:("Arial",)+latin-sans,size:10pt,weight:"bold",[Funding]))
      if present("funding"){s("funding")}else if g("no_funding",d:false){[The authors received no funding for this research or publication.]}
    }
  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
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
  let graphic-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{
    c.at("children",default:()).map(graphic-alt).flatten()+graphic-alt(c.at("body",default:none))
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
        show selector(text).or(raw,heading,ref,math.equation,list,enum,parbreak,line,rect,pagebreak):none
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
    let ethical()=if present("body") or ("ethics","consent","research-access-reasons","research-transparency").any(k=>has(safe(k))){
      if method==none{heading(numbering:none)[Methods]}
      for (label,k) in (([Ethics approval:],"ethics"),([Informed consent:],"consent"),([Data access restrictions:],"research-access-reasons")){
        if has(safe(k)){block(width:100%,[#strong(label) #safe(k)])}
      }
      heading(level:2,numbering:none)[Design and Analysis Transparency];safe("research-transparency");parbreak()
      if ("stage-data-analysis","stage-timeline","stage-protocol-status","stage-deviations").any(present){section("Data Analysis","stage-data-analysis");section("Proposed Timeline","stage-timeline");section("Protocol Status","stage-protocol-status");section("Protocol Deviations","stage-deviations")}
    }
    oni-run-in-headings({for (i,e) in nodes.enumerate(){if i==done{ethical()};e};if done==none{ethical()}},levels:(4,5))
    s("figures");s("tables")
  }
  let open-science()={
    if present("body") or ("preregistration","analysis-plan","open-data","open-materials","open-code","repository-material").any(k=>has(safe(k))){
      heading(numbering:none)[Open Science]
      for (label,k) in (([Preregistration of Studies and Analysis Plans],"preregistration"),([Analysis Plan],"analysis-plan"),([Open Data],"open-data"),([Open Materials],"open-materials"),([Open Analytic Code],"open-code")){
        heading(level:2,numbering:none,label);safe(k);parbreak()
      }
      if has(safe("repository-material")){heading(level:2,numbering:none)[Other Supplementary Material];safe("repository-material");parbreak()}
    }
  }
  let supplementary()={
    title(t:[Repository Supplementary Material])
    set figure(numbering:"E1")
    set math.equation(numbering:"(E1)")
    for k in (image,table){counter(figure.where(kind:k)).update(0)}
    counter(math.equation).update(0)
    s("supplement")
  }
  if mode in ("figures","tables","captions"){
    title(t:if mode=="figures"{[Figures]}else if mode=="tables"{[Tables]}else{[Figure and table captions]})
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture({main-text();appendix()},source-only:true,tables:mode!="figures",images:mode!="tables")
    if mode!="figures"{artwork(table,separate:true,captions-only:mode=="captions");section("Table legends","table-legends")}
    if mode!="tables"{artwork(image,separate:true,captions-only:mode=="captions");section("Figure legends","figure-legends")}
  }else if mode=="title"{title-sheet(abstract-too:true)}
  else if mode=="cover"{if named{title();block(people.map(a=>a.name).join(", "));if has(g("correspondence_address")){block(g("correspondence_address"))};section("Letter to editors","cover-letter")}}
  else if mode=="reviewer-response"{title(t:[Response to Reviewers]);s("reviewer-response");block([The Author(s)])}
  else if mode=="supplement"{supplementary();refs()}
  else{
    if named{
      title-sheet()
      if present("body") or present("abstract"){pagebreak(weak:true)}
    }
    title()
    if has(g("subtitle")){block(width:100%,align(center,emph(g("subtitle"))))}
    abstract()
    main-text();appendix()
    if named{section("Acknowledgments","acknowledgements")}
    if has(safe("ai-declaration")){heading(numbering:none)[Declaration of Generative AI and AI-assisted technologies in the writing process];safe("ai-declaration")}
    section("Notes","notes")
    refs();open-science()
    if mode=="complete"{
      section("Figure legends","figure-legends");section("Table legends","table-legends")
      if present("supplement"){pagebreak(weak:true);supplementary()}
      if named{section("Letter to editors","cover-letter")};if present("reviewer-response"){section("Response to reviewers","reviewer-response")}
    }else{
      section("Figure legends","figure-legends");section("Table legends","table-legends")
      if present("supplement"){notice("Supplementary material is deposited in a public repository; export Repository supplement to view the material.","补材存于公开仓储；可导出仓储补充材料查看。","補材存於公開倉儲；可匯出倉儲補充資料查看。")}
      if present("reviewer-response"){notice("Response to reviewers is supplied separately.","审稿回复另交。","審稿回覆另交。")}
      if named and present("cover-letter"){notice("Letter to editors is supplied separately.","投稿信另交。","投稿信另交。")}
    }
  }
}
