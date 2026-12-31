#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","participant-reimbursement","data-availability","ethics-statement","competing-interests","consent-participate","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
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
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("position",default:"")){[, #x.position]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption.where(position:top): set block(sticky:true)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt)
  set table(stroke:(x:none,y:0.45pt),inset:(x:4pt,y:4pt))
  let source-art(content,eaddenda:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art>])
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<dar-endnote>).any(m=>m.value.loc==f.note.location()) and not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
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
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind )
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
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
  let part=g("document_part",d:"initial")
  let kind=g("article_type",d:"original")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
  let title-page()={
    if meta.is_blind{title-line()}else{author-front()}
    if has(g("running_title")){block([Running title: #g("running_title")])}
    if not meta.is_blind and has(g("phone")){block([Telephone: #g("phone")])}
    if has(g("word_count")){block([Main text word count: #g("word_count")])}
    if not meta.is_blind{
      sec("group-authorship",[Group authorship])
      sec("funding",[Funding])
      sec("industry-support",[Industry and other material support])
      heading(numbering:none,[Conflicts of interest])
      if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{
        for x in a{block([#x.name has no interests to declare.])}
      }
      heading(numbering:none,[Constraints on publishing])
      if has(s("publishing-constraints")){s("publishing-constraints")}else if g("no_constraints",d:false){[None.]}
      heading(numbering:none,[Author contribution statement])
      if g("author_certified",d:false){[Each author certifies that their contribution to this work meets the standards of the International Committee of Medical Journal Editors.]}
      sec("author-contributions",[Author contributions])
    }else{sec("funding",[Funding]);sec("competing-interests",[Conflicts of interest]);sec("author-contributions",[Author contributions])}
  }
  let extras()={
    sec("ethics-statement",[Ethics approval])
    sec("consent-participate",[Consent to participate])
    sec("participant-reimbursement",[Participant reimbursement])
    sec("ai-declaration",[AI use])
  }
  let manuscript-body()={
    show footnote:f=>{
      counter("dar-endnote").step()
      context{let n=counter("dar-endnote").get().first();[#super(str(n))#metadata((n:n,loc:f.location(),body:f.body))<dar-endnote>]}
    }
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let is-method(e)=e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Materials and Methods],[Methodology])
    let done=false
    let in-method=false
    for e in nodes{
      if in-method and e.func()==heading and e.at("depth",default:0)==1 and not done{extras();done=true}
      e
      if is-method(e){in-method=true}
    }
    if not done{extras()}
  }
  let notes()=context{
    let entries=query(selector(<dar-endnote>).before(here()))
    if entries.len()>0 or has(s("endnotes")){
      heading(numbering:none,[Endnotes])
      for m in entries{block(width:100%,[#m.value.n. #m.value.body])}
      s("endnotes")
    }
  }
  if part=="title-page"{title-page();return}
  if part=="graphical-abstract"{show figure.where(kind:image):f=>f.body;s("graphical-abstract");return}
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("funding",[Funding source]);sec("competing-interests",[Conflicts of interest]);sec("ai-declaration",[Declaration of AI use])};return}
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("tables"));source-art(s("figures"));source-art(render-appendix(),eaddenda:true)
    if part=="supplement"{set figure(numbering:"S1");set heading(numbering:"I.1");sec("supplementary",[Supplementary material]);bib([References],12pt,15.6pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  title-page()
  if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
  let orig=(("abstract-background",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-discussion",[Discussion and Conclusions]),("abstract-conclusions",[Conclusions]))
  let review=(("abstract-issues",[Issues]),("abstract-approach",[Approach]),("abstract-key-findings",[Key Findings]),("abstract-implications",[Implications]),("abstract-conclusions",[Conclusion]))
  let case=(("abstract-background",[Introduction]),("abstract-case",[Case Presentation]),("abstract-discussion",[Discussion and Conclusions]),("abstract-conclusions",[Conclusions]))
  let all=(orig+review+case).map(x=>x.first()).dedup()
  let chosen=if kind=="review"{review}else if kind=="case"{case}else{orig}
  if has(s("abstract")) or all.any(k=>has(s(k))){
    heading(numbering:none,[Abstract])
    if has(s("abstract")){s("abstract");parbreak()}
    if kind in ("original","brief","review","case"){
      for (k,label) in chosen{
        if has(s(k)) and k!="abstract-conclusions"{block(width:100%,[#strong(label): #s(k)#if k=="abstract-discussion" and has(s("abstract-conclusions")){[ #s("abstract-conclusions")] }])}
      }
      if has(s("abstract-conclusions")) and (kind=="review" or not has(s("abstract-discussion"))){block([#strong(if kind=="review"{[Conclusion]}else{[Discussion and Conclusions]}): #s("abstract-conclusions")])}
      let unused=all.filter(k=>not chosen.any(x=>x.first()==k)).map(s).filter(has)
      if unused.len()>0{if part=="preview"{unused.join([ ]);parbreak()}else{block([Additional abstract sections for other article types are retained in Complete proof.])}}
    }else{all.map(s).filter(has).join([ ]);parbreak()}
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  if has(s("graphical-abstract")){{show figure.where(kind:image):set figure(numbering:none,outlined:false);show figure.where(kind:image):f=>f.body;sec("graphical-abstract",[Graphical abstract])}}
  if kind in ("original","brief","review","case") or part=="preview"{
    if has(s("key-points")) or part=="revision"{heading(numbering:none,[Key point summary]);s("key-points")}
  }else if has(s("key-points")){block([Key point summaries are not required for this article type; they remain in Complete proof.])}
  manuscript-body()
  sec("conclusion",[Conclusions])
  sec("data-availability",[Data availability])
  sec("consent-publication",[Consent for publication])
  if not meta.is_blind and (has(s("acknowledgements")) or has(g("trial_registration")) or has(s("group-members"))){
    heading(numbering:none,[Acknowledgements])
    s("acknowledgements")
    s("group-members")
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
  }else if meta.is_blind and has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
  notes()
  bib([References],12pt,15.6pt)
  s("tables")
  s("figures")
  sec("figure-legends",[Figure legends])
  render-appendix()
  if part=="preview"{sec("supplementary",[Supplementary material]);if not meta.is_blind{sec("cover-letter",[Cover letter])}}
  else{
    if has(s("supplementary")){block([Supporting information is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
