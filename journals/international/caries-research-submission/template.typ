#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("sponsor-role","consent-publication","reporting-checklist","data-availability","ethics-statement","competing-interests","consent-participate","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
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
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let title-line()=if has(meta.title){
    align(center,block(width:100%,below:10pt,text(font:("Cambria",)+latin-serif,weight:"bold",style:"italic",size:14pt,[#(original:[Research Article],registered-results:[Registered Report – Results (Stage 2)],review:[Review Article],systematic:[Systematic Review],brief:[Brief Report],methods:[Methods Article],protocol:[Methods Article for a Study Protocol],registered-protocol:[Registered Report – Protocol (Stage 1)],letter:[Letter]).at(g("article_type",d:"original"))#linebreak()#meta.title])))
  }
  let author-front()={
    title-line()
    if a.len()>0{
      block(width:100%,below:8pt,align(center,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("position",default:"")){[, #x.position]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in equal{if x==equal.first(){footnote(numbering:n=>"†",[#equal.map(y=>y.name).join(" and ") contributed equally.])}else{super("†")}}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])} ]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:(top:25mm,left:25mm,right:25mm,bottom:20mm),numbering:"1",number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,size:11pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"GB")
  set par(leading:9.15pt,spacing:15.15pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:if g("line_numbers",d:true) and g("document_part",d:"main") in ("main","preview"){"1"}else{none},numbering-scope:"document")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(font:("Cambria",)+latin-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"normal")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:1):h=>{set text(size:if h.body in ([Abstract],[Statements],[References],[Figure legends]){13pt}else{12pt});h}
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.caption: set par(first-line-indent:0pt,leading:9.15pt,spacing:15.15pt,justify:false)
  show figure.caption.where(position:top): set block(sticky:true)
  show table.cell: set par(leading:9.15pt,spacing:15.15pt,first-line-indent:0pt)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, eaddenda:false) = {
    show (if main{figure.where(kind:table)}else{selector(figure.where(kind:image)).or(figure.where(kind:table))}): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} appears at the end of the manuscript.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table appears at the end of the manuscript.])}])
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
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{
      oni-figure-layout(p)
      if p.kind==image{let alts=image-alt(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup();block(width:100%,above:3pt,[*Alt text:* #if alts.len()>0{alts.join("; ")}else{[Provide alternative text describing the figure.]}])}
    }
  })
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if kind==image{let alts=image-alt(x.body).filter(a=>a not in (none,"") and a!=alt-plain(x.title)).dedup();block(width:100%,above:3pt,[*Alt text:* #if alts.len()>0{alts.join("; ")}else{[Provide alternative text describing the figure.]}])}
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
  let title-page()={
      if meta.is_blind{title-line()}else{author-front()}
    if not meta.is_blind and has(g("phone")){block([Telephone: #g("phone")])}
    if has(g("short_title")){block([Short Title: #g("short_title")])}
    if not meta.is_blind{sec("group-authorship",[Group authorship])}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let done=false
    for e in nodes{e;if not done and e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Materials and Methods],[Methodology]){sec("ai-declaration",[AI disclosure]);done=true}}
    if not done{sec("ai-declaration",[AI disclosure])}
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("ai-declaration",[AI disclosure])};return}
  if part=="graphical-abstract"{
    set page(width:127mm,height:auto,margin:0pt,numbering:none)
    show figure.where(kind:image):f=>f.body
    s("graphical-abstract")
    return
  }
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())
    if part=="supplement"{sec("supplementary",[Supplementary material]);sec("reporting-checklist",[Reporting checklist]);bib([References],11pt,9.15pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  title-page()
  let kind=g("article_type",d:"original")
  let ab=("abstract","abstract-background","abstract-research-question","abstract-methods","abstract-results","abstract-conclusions","abstract-significance","abstract-summary","abstract-key-messages")
  if ab.any(k=>has(s(k))){
    if kind=="letter" and part!="preview"{block([Letters do not include an abstract. The complete proof retains this text.])}
    else{
      pagebreak(weak:true)
      heading(numbering:none,[Abstract])
      s("abstract")
      let labels=if kind=="review"{(([Background],("abstract-background","abstract-research-question")),([Summary],("abstract-summary","abstract-methods","abstract-results")),([Key Messages],("abstract-key-messages","abstract-conclusions","abstract-significance")))}else if kind in ("methods","protocol","registered-protocol"){(([Introduction],("abstract-background","abstract-research-question")),([Methods],("abstract-methods","abstract-results","abstract-summary")),([Conclusion],("abstract-conclusions","abstract-significance","abstract-key-messages")))}else{(([Introduction],("abstract-background","abstract-research-question")),([Methods],("abstract-methods",)),([Results],("abstract-results","abstract-summary")),([Conclusion],("abstract-conclusions","abstract-significance","abstract-key-messages")))}
      for (label,keys) in labels{let bits=keys.map(s).filter(has);if bits.len()>0{block([#strong(label): #bits.join([ ])])}}
      if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
      s("data-identifier")
    }
  }
  sec("lay-summary",[Lay summary])
  if has(s("body")){pagebreak(weak:true)}
  source-art({manuscript-body();s("tables");s("figures")},main:true)
  if has(s("body")) or ("acknowledgements","funding","competing-interests","ethics-statement","consent-participate","author-contributions","data-availability").any(k=>has(s(k))){
    pagebreak(weak:true)
    heading(numbering:none,[Statements])
    if not meta.is_blind{sec("acknowledgements",[Acknowledgement])}
    if kind not in ("letter","review") or has(s("ethics-statement")) or has(s("consent-participate")){heading(numbering:none,level:2,[Statement of Ethics]);s("ethics-statement");s("consent-participate")}
    sec("consent-publication",[Consent for publication])
    heading(numbering:none,level:2,[Conflict of Interest Statement])
    if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("conflict_status")=="none"{[The authors declare no competing interests.]}
    heading(numbering:none,level:2,[Funding Sources])
    if has(s("funding")){s("funding")}else if not meta.is_blind and g("no_funding",d:false){[None declared.]}
    sec("sponsor-role",[Role of the funding source])
    heading(numbering:none,level:2,[Author Contributions])
    s("author-contributions")
    heading(numbering:none,level:2,[Data Availability Statement])
    s("data-availability")
  }
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true)}
  bib([References],11pt,9.15pt)
  source-art(render-appendix(),main:true)
  set par.line(numbering:none)
  if not meta.is_blind{sec("group-members",[Group members])}
  sec("supplementary-caption",[Supplementary material captions])
  separate-art(table,tail:true)
  sec("figure-legends",[Additional figure legends])
  if part=="preview"{sec("supplementary",[Supplementary material]);sec("reporting-checklist",[Reporting checklist]);sec("graphical-abstract",[Graphical abstract]);if not meta.is_blind{sec("cover-letter",[Cover letter])}}
  else{
    if has(s("supplementary")) or has(s("reporting-checklist")){block([Supplementary material and reporting checklist are supplied separately.])}
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if not meta.is_blind and (has(s("cover-letter"))){block([Cover letter is supplied separately.])}
  }
}
