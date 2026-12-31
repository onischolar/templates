#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:top+right)
  set par.line(numbering:if g("line_numbers",d:true) and mode in ("manuscript","complete"){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)])
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  set footnote.entry(separator:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<jvs-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<jvs-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("jvs-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("jvs-table-symbol").step()
        context{
          let n=counter("jvs-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<jvs-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph[Note.] #general])}
    context for m in query(selector(<jvs-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(m.value.mark) #m.value.body])
    }
  }
  let art-caption(kind,n,t)={
    if n!=none{block(width:100%,sticky:true,strong([#if kind==table{[Table]}else{[Figure]} #n]))}
    if has(t){block(width:100%,sticky:true,emph(t))}
  }
  show: if mode in ("tables","figures","legends"){it=>it}else{oni-figures.with(layout:p=>context{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    if p.kind==table{table-body(p.body,general:p.note)}else{p.body}
    if not p.above{p.captions}
    if p.kind!=table and p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  })}
  let title(t:meta.title)=if has(t){if t==meta.title{block(g("article_type",d:"Research Report"))};block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    for (i,a) in authors.enumerate(){
      block([#let name-parts=a.name.split(" ");#if name-parts.len()>1{[#name-parts.slice(0,-1).join(" ") #strong(name-parts.last())]}else{strong(a.name)}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){
        if has(v){block(v)}
      }
      if corr!=none and a==corr{block([Corresponding author: #a.name#if has(g("correspondence_degree")){[, #g("correspondence_degree")] }])}
    }
    section("contact-details",[Correspondence])
    section("author-note",[Author note])
    if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
    if has(g("correspondence_address")){block([Postal address: #g("correspondence_address")])}
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
    section("prior-presentation",[Prior presentation])
    for (l,v) in (([Running title],g("running_title")),([Classification],g("classification")),([Reporting guidelines],g("reporting_guidelines"))){if has(v){block([#l: #v])}}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Declarations]
    let fields=(("author-contributions",[Author Contributions (CRediT)]),("funding",[Funding]),("acknowledgements",[Acknowledgments]),("conflicts",[Conflict of Interest (Competing Interests)]),("data-availability",[Data Availability Statement]),("code-availability",[Code Availability]),("consent-publication",[Consent for Publication]),("ethics",[Ethics Approval and Consent to Participate]))
    for (k,l) in fields{
      heading(numbering:none,level:2,l)
      let v=if named{s(k)}else if k in ("author-contributions","acknowledgements"){none}else{s(safe(k))}
      if has(v){v;parbreak()}else if named and k=="funding" and g("no_funding",d:false){[This research received no external funding.];parbreak()}else if k=="conflicts" and g("no_competing_interests",d:false){[The authors declare no conflicts of interest.];parbreak()}else{[Not applicable.];parbreak()}
      if k=="ethics" and has(s(safe("consent"))){s(safe("consent"));parbreak()}
    }
  }
  let abstract()={
    let kind=g("article_type",d:"Research Report")
    let imp=([Importance],s("abstract-background"))
    let obj=([Objective],s("abstract-objectives"))
    let meth=([Methods],(s("abstract-methods"),s("abstract-design"),s("abstract-interventions"),s("abstract-main-outcomes"),s("abstract-ethics"),s("abstract-data-resources"),s("abstract-study-selection"),s("abstract-data-extraction")).filter(has).join([ ]))
    let res=([Results],(s("abstract-results"),s("abstract-case-presentation")).filter(has).join([ ]))
    let conc=([Conclusions and Relevance],s("abstract-conclusions"))
    let design=([Design/Setting/Patients],(s("abstract-design"),s("abstract-methods"),s("abstract-ethics"),s("abstract-data-resources"),s("abstract-study-selection"),s("abstract-data-extraction")).filter(has).join([ ]))
    let exposure=([Intervention(s) or Exposure(s)],s("abstract-interventions"))
    let outcomes=([Main Outcomes and Measures],s("abstract-main-outcomes"))
    let trial=([Trial Registration],s("trial-registration"))
    let ethics=([Ethics approval],s("abstract-ethics"))
    let parts=if kind=="Clinical Trial"{(imp,obj,design,exposure,outcomes,res,conc,trial)}
    else if kind=="Clinical Study Protocol"{(imp,obj,([Design/Setting/Patients],(s("abstract-design"),s("abstract-methods"),s("abstract-case-presentation"),s("abstract-data-resources"),s("abstract-study-selection"),s("abstract-data-extraction")).filter(has).join([ ])),([Exposures],s("abstract-interventions")),outcomes,trial,ethics,([Conclusions and Relevance],(s("abstract-results"),s("abstract-conclusions")).filter(has).join([ ])))}
    else if kind=="Case Report"{(imp,([Case presentation],(s("abstract-objectives"),s("abstract-case-presentation"),s("abstract-methods"),s("abstract-results"),s("abstract-design"),s("abstract-interventions"),s("abstract-main-outcomes"),s("abstract-ethics"),s("abstract-data-resources"),s("abstract-study-selection"),s("abstract-data-extraction")).filter(has).join([ ])),conc)}
    else if kind=="Systematic Review"{(imp,obj,([Evidence Review],meth.last()),([Findings],res.last()),conc)}
    else if kind=="Meta-analysis"{(imp,obj,([Data Resources],s("abstract-data-resources")),([Study Selection],s("abstract-study-selection")),([Data Extraction and Synthesis],(s("abstract-data-extraction"),s("abstract-methods"),s("abstract-design"),s("abstract-interventions"),s("abstract-ethics")).filter(has).join([ ])),outcomes,res,conc)}
    else if kind=="Narrative Review"{(imp,([Observations],(s("abstract-objectives"),s("abstract-methods"),s("abstract-results"),s("abstract-case-presentation"),s("abstract-design"),s("abstract-interventions"),s("abstract-main-outcomes"),s("abstract-ethics"),s("abstract-data-resources"),s("abstract-study-selection"),s("abstract-data-extraction")).filter(has).join([ ])),conc)}
    else{(imp,obj,meth,res,conc)}
    let unstructured=kind in ("Current Issues/Policy","Guidelines/Consensus","Perspective")
    if has(s("abstract")) or parts.any(p=>has(p.last())){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for p in parts{if has(p.last()){if unstructured{p.last()}else{[*#p.first():* #p.last()]};parbreak()}}
    }
    if kind not in ("Clinical Trial","Clinical Study Protocol") and has(s("trial-registration")){block([*Trial registration:* #s("trial-registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix(first-new-page:true,hidden:false)=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      if not hidden and (i>0 or first-new-page){pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>if hidden{pdf.artifact([])}else{block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))}
        if cuts.len()==0{heading[Appendix]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let main-content()={
    let body=s("body")
    let ethical=s(safe("ethics"))
    let registration=s("trial-registration")
    let ai=s(safe("ai-declaration"))
    if has(body) and (has(ethical) or has(registration) or has(ai)){
      let items=body.at("children",default:(body,))
      let i=items.position(x=>x.func()==heading and x.depth<=2 and x.body in ([Methods],[METHODS],[Materials and Methods],[Materials and methods]))
      if i==none{body;section(safe("ethics"),[Ethics approval]);section("trial-registration",[Trial registration]);section(safe("ai-declaration"),[AI use])}else{items.slice(0,i+1).join();section(safe("ethics"),[Ethics approval]);section("trial-registration",[Trial registration]);section(safe("ai-declaration"),[AI use]);items.slice(i+1).join()}
    }else if has(body){body}else{section(safe("ethics"),[Ethics approval]);section("trial-registration",[Trial registration]);section(safe("ai-declaration"),[AI use])}
    s("tables");s("figures")
  }
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<jvs-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#text("--- insert ")#f.supplement#if n!=none{[ #n]}#text(" about here ---")]))}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none))<jvs-art>]}
        #if tables and not source-only and not tail{block(width:100%,above:6pt,below:6pt,align(center,text("--- insert table about here ---")))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<jvs-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    set par.line(numbering:none)
    let items=query(<jvs-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          align(left,table-body(x.body,general:x.note))
        }else{align(center,x.body);if x.n!=none{block(width:100%,strong([Figure #x.n]))}}
      }else if kind==image and x.caption!=none{art-caption(image,x.n,x.caption)}
      if (not display or kind==table) and x.translated!=none{block(x.translated)}
      if not display and kind!=table and x.note!=none{block(x.note)}
      if (not display or kind==table or mode=="figures") and x.footnotes!=none{x.footnotes}
    }
    if kind==image and not display{section("figure-legends",[Additional figure legends])}
  }
  let word-count()={
    if has(g("word_count")){block([Main text word count: #g("word_count")])}
  }
  let title-disclosures()=if named{declarations()}
  if mode=="title"{title();ident();title-disclosures();word-count()}
  else if mode=="graphical"{s("graphical-abstract")}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter");section("preprint-disclosure",[Preprint disclosure]);section("ai-declaration",[AI use disclosure])}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>if mode=="tables"{none}else{e}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect({s("body");s("tables");s("figures")},images:true,tables:true,source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Supplemental Digital Content]);title();s("supplement");section("supplement-legends",[Supporting information legends]);refs()}
  else{
    title()
    if named{ident();title-disclosures()}
    word-count()
    if named and authors.len()>0 and (has(s("abstract")) or has(s("body")) or meta.keywords_list.len()>0){pagebreak(weak:true)}
    abstract()
    collect(main-content(),images:true,tables:true,move:true,tail:false)
    if not named{declarations()}
    refs()
    appendix()
    context if query(<jvs-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);art(image)}
    context if query(<jvs-art>).any(m=>m.value.kind==table){pagebreak(weak:true);art(table,display:true)}
    if mode=="complete"{
      context if query(<jvs-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image,display:true)}
      section("supplement",[Supporting information])
      section("supplement-legends",[Supporting information legends])
      if named{section("cover-letter",[Cover letter]);section("preprint-disclosure",[Preprint disclosure])}
      section("graphical-abstract",[Graphical abstract])
    }else{
      if has(s("supplement")) or has(s("supplement-legends")){block([Supporting information is supplied separately.])}
      if named and (has(s("cover-letter")) or has(s("preprint-disclosure"))){block([The cover letter and preprint disclosure are supplied separately.])}
      if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    }
  }
}
