#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","funding","author-contributions","ai-methods") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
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
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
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
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.enumerate().map(((i,x))=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:12pt,sticky:true)
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show figure.caption.where(position:top): set block(sticky:true)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:6pt)
  set table(inset:(x:4pt,y:4pt))
  let part=g("document_part",d:"main")
  let article=g("article_type",d:"original")
  let source-art(content, main:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
      if main{block(width:100%,if article=="letter" and part!="preview"{[#f.supplement #n is not accepted for a letter; retained in the complete proof.]}else{[#f.supplement #n is supplied separately. The caption follows the references.]})}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
      if main{block(if article=="letter" and part!="preview"{[Tables are not accepted for letters; retained in the complete proof.]}else{[Table is supplied separately.]})}
    }
    if main{content
    }else{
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
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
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
  let separate-art(kind, legends:false, tail:false, art-only:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,if art-only{[#x.supplement #x.n]}else{caption})}
      if not art-only and x.translated!=none{block(x.translated)}
      if not art-only and not (kind==table and legends) and x.note!=none{block(x.note)}
      if not art-only and not (kind==table and legends){x.footnotes}
    }
  }
  let render-appendix() = if has(s("appendix")) {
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
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:5pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
  }
  let title-line()=if has(meta.title){block(width:100%,below:10pt,strong(meta.title))}
  let title-front()={
    block((original:[Original Article],systematic:[Original Article – Systematic Review],review:[Review],technical:[Technical Developments],methodology:[Methodology / Study Design],guideline:[Guideline],statement:[Statement],letter:[Letter to the Editor]).at(article))
    author-front()
    if not meta.is_blind and has(g("equal_contribution")){block(g("equal_contribution"))}
  }
  let abstract()={
    let keys=((("abstract-objective","abstract-background"),[Objectives]),(("abstract-methods",),[Materials and methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusion]))
    let present=has(s("abstract")) or keys.any(x=>x.first().any(k=>has(s(k)))) or meta.keywords_list.len()>0
    if article=="letter" and part!="preview"{if present{block([Abstract and keywords are not accepted for a letter; retained in the complete proof.])}}
    else{
      if has(s("abstract")) or keys.any(x=>x.first().any(k=>has(s(k)))){heading(numbering:none,[Abstract]);s("abstract");for (group,l) in keys{if group.any(k=>has(s(k))){block(if article in ("original","systematic"){[*#l:* #group.map(s).join([ ])]}else{group.map(s).join([ ])})}}}
      if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    }
    if article!="letter" or part=="preview"{
      if has(s("body")) or ("key-question","key-findings","critical-relevance").any(k=>has(s(k))){
        heading(numbering:none,[Key points])
        for (k,l) in (("key-question",if article=="guideline"{[Recommendation 1]}else if article=="technical"{[Technical innovation]}else if article=="methodology"{[Novel method / design]}else{[Question]}),("key-findings",if article=="guideline"{[Recommendation 2]}else if article=="technical"{[Problem addressed]}else if article=="methodology"{[Methodological innovation]}else{[Findings]}),("critical-relevance",if article=="guideline"{[Recommendation 3]}else if article=="technical"{[Expected impact]}else if article=="methodology"{[Scientific relevance]}else{[Relevance Statement]})){block([*#l:* #s(k)])}
      }
      sec("abbreviations",[List of abbreviations])
    }else if ("key-question","key-findings","critical-relevance","abbreviations").any(k=>has(s(k))){block([Key points and abbreviations are not accepted for letters; retained in the complete proof.])}
  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=false
    let done=false
    let ethics()= {s("ethics-statement");s("consent-participate");s("animal-studies")}
    let extra(level:2)=if has(s("ai-methods")){heading(numbering:none,level:level,[Use of AI]);s("ai-methods")}
    for e in nodes{
      if e.func()==heading and e.at("depth",default:0)==1{
        if method and not done{extra();done=true}
        method=e.body in ([Methods],[Materials and Methods],[Materials and methods],[Method],[Methodology])
      }
      e
      if e.func()==heading and e.at("depth",default:0)==1 and method{ethics()}
    }
    if not done{if not method{ethics()};extra(level:1)}
  }
  let declarations()={
    if part=="declarations"{align(center,text(size:14pt,weight:"bold",[DECLARATIONS]))}else{heading(numbering:none,[Declarations])}
    for (k,l) in (("ethics-statement",[Ethics approval and consent to participate]),("consent-publication",[Consent for publication]),("data-availability",[Availability of data and materials]),("competing-interests",[Competing interests]),("funding",[Funding]),("author-contributions",[Authors' contributions]),("acknowledgements",[Acknowledgements]),("author-information",[Authors' information])){
      if k!="author-information" or (not meta.is_blind and has(s(k))){heading(numbering:none,l);if not meta.is_blind or k not in ("acknowledgements","author-information"){s(k)};if k=="ethics-statement"{s("consent-participate");s("animal-studies")};if k=="competing-interests" and not meta.is_blind{s("editorial-board-disclosure")}}
    }
  }
  let graph()={
    set page(width:960pt,height:540pt,margin:0pt,numbering:none)
    set text(font:("Arial Black",)+latin-sans,size:24pt,weight:"bold")
    pdf.artifact(place(top+left,rect(width:960pt,height:540pt,stroke:6pt+rgb("#6BE94A"),fill:none)))
    place(top+left,dx:27.34pt,dy:10.74pt,block(width:675.67pt,height:102.27pt,align(horizon,text(size:32pt,fill:rgb("#6BE94A"),meta.title))))
    place(top+left,dx:27.34pt,dy:113.01pt,block(width:289.82pt,height:282.58pt,{set text(font:("Arial",)+latin-sans,size:20pt,weight:"regular");if has(s("graphical-abstract-points")){s("graphical-abstract-points")}else{for k in ("key-question","key-findings"){if has(s(k)){block(s(k))}}}}))
    place(top+left,dx:317.16pt,dy:113.01pt,block(width:634.15pt,height:282.58pt,align(center+horizon,{show figure:f=>{f.body;if f.caption!=none{text(size:18pt,style:"italic",f.caption.body)}};s("graphical-abstract");if has(s("graphical-abstract-legend")){text(size:18pt,style:"italic",s("graphical-abstract-legend"))}})))
    place(top+left,dx:27.34pt,dy:398.26pt,block(width:905.28pt,height:36.97pt,align(horizon,if has(s("graphical-abstract-summary")){s("graphical-abstract-summary")}else{s("critical-relevance")})))
    place(top+left,dx:256.45pt,dy:468.66pt,block(width:676.18pt,height:46.4pt,align(center+horizon,text(size:16pt,fill:rgb("#6BE94A"),[Eur Radiol Exp#if has(g("graphical_year")){[ (#g("graphical_year"))]} #if a.len()>0{a.first().name;if a.len()>1{[ et al.]}}#if has(g("graphical_doi")){[ DOI: #g("graphical_doi")]}]))))
  }
  if part=="title-page"{title-front();return}
  if part=="cover-letter"{title-line();if not meta.is_blind{contact();sec("cover-letter",[Cover letter])};return}
  if part=="declarations"{set page(paper:"a4",margin:(left:70.85pt,right:70.85pt,top:70.85pt,bottom:56.7pt),numbering:none);set text(font:("Aptos",)+latin-sans,size:11pt);show heading:set text(size:11pt,weight:"bold");set par(leading:5pt,spacing:8pt);declarations();return}
  if part=="graphical-abstract"{graph();return}
  if part=="supplement"{
    title-line()
    set figure(numbering:n=>"S"+str(n))
    sec("supplementary",[Supplementary material])
    sec("supplementary-caption",[Supplementary legends])
    bib([References],12pt,8.7pt)
    return
  }
  if part in ("figures","tables","captions"){
    source-art({manuscript-body();s("tables");s("figures");render-appendix()})
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    if part=="captions"{s("figure-legends")}
    return
  }
  {
    title-front()
    if has(s("body")) or has(s("abstract")){pagebreak(weak:true);title-line()}
    abstract()
    source-art({manuscript-body();s("tables");s("figures");render-appendix()},main:true)
    if part=="preview"{declarations()}else if has(s("body")){block([Declarations are supplied separately.])}
    bib([References],12pt,8.7pt)
  }
  if article!="letter" or part=="preview"{
    context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Table captions]);separate-art(table,legends:true)}
  }
  context if (article!="letter" or part=="preview") and (query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends"))){
    pagebreak(weak:true)
    heading(numbering:none,[Figure legends])
    separate-art(image,legends:true)
    s("figure-legends")
  }
  if part=="preview"{
    separate-art(table,tail:true)
    separate-art(image,tail:true,art-only:true)
    sec("supplementary",[Supplementary material])
    sec("supplementary-caption",[Supplementary legends])
    if ("graphical-abstract","graphical-abstract-points","graphical-abstract-legend","graphical-abstract-summary").any(k=>has(s(k))){heading(numbering:none,[Graphical abstract]);s("graphical-abstract-points");s("graphical-abstract");s("graphical-abstract-legend");s("graphical-abstract-summary")}
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block([Supplementary material is supplied separately.])}
    if ("graphical-abstract","graphical-abstract-points","graphical-abstract-legend","graphical-abstract-summary").any(k=>has(s(k))){block(if article=="letter"{[Graphical abstracts are not accepted for letters; retained in the complete proof.]}else{[Graphical abstract is supplied separately.]})}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
