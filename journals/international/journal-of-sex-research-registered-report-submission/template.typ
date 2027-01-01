#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("ethics-statement","competing-interests","consent-participate","funding","author-contributions","data-availability","code-availability","methods-ai","consent-publication") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(numbering:none,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:36pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    let c=a.filter(x=>x.at("corresponding",default:false))
    if c.len()==0{let e=a.filter(x=>has(x.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x in c{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    set par(first-line-indent:0pt)
    align(center,{
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,align(center,meta.title)))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("position",default:"")){[, #x.position]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    })
    contact()
  }
  let running=g("short_title")
  if not has(running){
    for w in str(meta.title).split(" "){
      let candidate=if running==""{w}else{running+" "+w}
      if candidate.len()>50{break}
      running=candidate
    }
  }
  set page(paper:"us-letter",margin:1in,header:context{set par(first-line-indent:0pt);grid(columns:(1fr,auto),upper(running),str(counter(page).get().first()))},footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:21pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):it=>[#strong[#emph[#it.body.]]#h(0.3em)]
  show heading.where(level:5):it=>[#emph[#it.body.]#h(0.3em)]
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)

  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content, main:false, eaddenda:false) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#"["#f.supplement #if n!=none{n} near here#"]"])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([[Table near here]])}])
    if main{content}else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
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
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,[#strong([Table #x.n])#linebreak()#if x.title!=none{emph(x.title)}])}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          {
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
            set figure(numbering:n=>letter+"."+str(n))
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:8.7pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,align(center,meta.title)))}
  let title-page()={
    if meta.is_blind{title-line()}else{author-front();sec("author-note",[Author Note])}
  }
  let declarations()={
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    sec("competing-interests",[Disclosure statement])
    sec("funding",[Funding])
    sec("ethics-statement",[Ethics statement]);sec("consent-participate",[Consent to participate]);sec("consent-publication",[Consent for publication]);sec("data-availability",[Data availability statement]);sec("code-availability",[Code availability]);sec("author-contributions",[Author contributions]);sec("methods-ai",[Use of artificial intelligence])
  }
  let stage=g("registered_stage",d:"stage1")
  let manuscript-body()={
    set heading(numbering:none)
    oni-run-in-headings(s("body"))
    sec("pilot-studies",[Non-registered studies and pilot data])
    sec("registered-methods",[Registered Study: Methods])
    sec("analysis-plan",[Analysis plan])
    sec("outcome-neutral-criteria",[Outcome-neutral criteria])
    sec("study-timeline",[Study timeline])
    if stage=="stage2" or part=="preview"{
      sec("registered-results",[Registered results]);sec("exploratory-analyses",[Exploratory analyses]);sec("registered-discussion",[Discussion])
    }else if ("registered-results","exploratory-analyses","registered-discussion").any(k=>has(s(k))){block([Stage 2 analyses are retained in the complete proof and are not part of Stage 1.])}
  }
  let cover()={
    if not meta.is_blind{
      sec("cover-letter",[Cover letter]);sec("cover-scientific-case",[Scientific case]);sec("cover-support-approvals",[Support and approvals]);sec("cover-timeline",[Anticipated timeline]);sec("cover-data-commitment",[Data and materials commitment]);sec("cover-withdrawal-agreement",[Withdrawal agreement]);sec("cover-post-ipa-confirmation",[Post-IPA data collection confirmation])
    }
  }
  if part=="title-page"{title-page();block([Registered Report: #if stage=="stage1"{[Stage 1]}else{[Stage 2]}]);return}
  if part=="cover-letter"{author-front();cover();return}
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())
    if part=="supplement"{sec("supplementary",[Supplementary material]);sec("supplementary-caption",[Supplementary legends]);bib([References],12pt,15.6pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  title-page()
  if has(s("body")){block([Registered Report: #if stage=="stage1"{[Stage 1]}else{[Stage 2]}])}
  if not ("abstract","body","tables","figures","appendix","bibliography","bib_manual","supplementary","supplementary-caption","pilot-studies","registered-methods","analysis-plan","outcome-neutral-criteria","study-timeline","registered-results","exploratory-analyses","registered-discussion","ethics-statement","funding","competing-interests","cover-letter").any(k=>has(s(k))) and meta.keywords_list.len()==0{return}
  if has(s("abstract")) or has(s("body")){pagebreak(weak:true)}
  if has(s("abstract")){
    heading(numbering:none,[Abstract]);set par(first-line-indent:0pt);s("abstract")
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  context if has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true)}
  title-line()
  source-art({manuscript-body();s("tables");s("figures")},main:true)
  declarations()
  bib([References],12pt,15.6pt)
  source-art(render-appendix(),main:true)
  separate-art(table,tail:true)
  if part=="preview"{separate-art(image,tail:true)}
  context if (query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends"))){
    pagebreak(weak:true)
    heading(numbering:none,[Figure captions])
    separate-art(image,legends:true)
    s("figure-legends")
  }
  if part=="preview"{
    sec("supplementary",[Supplementary material]);sec("supplementary-caption",[Supplementary legends])
    cover()
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block([Supplementary material is supplied separately.])}
    if not meta.is_blind and ("cover-letter","cover-scientific-case","cover-support-approvals","cover-timeline","cover-data-commitment","cover-withdrawal-agreement","cover-post-ipa-confirmation").any(k=>has(s(k))){block([Cover letter is supplied separately.])}
  }
}
