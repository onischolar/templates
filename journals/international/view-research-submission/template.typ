#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","ai-declaration","ethics-statement","consent","trial-registration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")))
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote(x.note)}#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(str(i+1)) #u.name]))}
    }
    contact()
    if has(g("running_title")){block(width:100%,[Running title: #g("running_title")])}
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:5.4pt,spacing:7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}),inset:(x:4pt,y:4pt))

  show footnote.entry:f=>context {if not query(<ff-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<ff-source-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("ff-table-note").update(0)
    {
      show footnote:f=>{
        counter("ff-table-note").step()
        context{
          let n=counter("ff-table-note").get().first()-1
          let mark=("†","‡","§","¶").at(calc.rem(n,4))* (calc.floor(n/4)+1)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ff-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<ff-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let appendix(body)=if has(body){
    let pieces=body.at("children",default:(body,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  let capture(contents,source-only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,title:title,body:if p==none{f.body}else{p.body},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<ff-art>])
        if not source-only{block(width:100%,align(center,[#f.supplement #n is provided #if f.kind==table{[after the references]}else{[in the separate artwork file]}.]))}
      }else if not source-only{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,title:none,body:t,note:none,translated:none,footnotes:[],supplement:[Table]))<ff-art> #if not source-only{block(width:100%,align(center,[Table appears after the references.]))}])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ff-source-note>])}
      pdf.artifact(contents)
    }else{contents}
  }
  let arts(kind,legends:false,breaks:true)=context{
    let items=query(<ff-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if breaks and i>0{pagebreak(weak:true)}
      let caption=if x.title==none and x.n==none{none}else{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind==image and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(width:100%,x.translated)}
      if x.note!=none{block(width:100%,x.note)}
      if not legends{x.footnotes}
    }
  }
  let part=g("document_part",d:"main")
  let complete=part=="preview"
  let all-art()={
    capture(s("body"),source-only:true)
    capture(s("tables"),source-only:true)
    capture(s("figures"),source-only:true)
    capture(appendix(s("appendix")),source-only:true)
  }
  let thanks()=if not meta.is_blind and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none)[Acknowledgments]
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(s("funding")){s("funding")}
  }
  let cover()=if not meta.is_blind{
    author-front()
    sec("cover-letter",[Cover Letter])
    sec("author-contributions",[Author Contributions])
  }
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    all-art()
    if part=="captions"{sec("figure-legends",[Figure Legends])}
    arts(if part=="tables"{table}else{image},legends:part=="captions",breaks:part!="captions")
    return
  }
  if part=="title-page"{author-front();thanks();return}
  if part=="cover-letter"{cover();return}
  if part=="supplement"{sec("supplementary",[Supporting Information]);return}
  let bios()=if not meta.is_blind and has(s("author-biographies")){
    heading(numbering:none)[Author Biographies]
    set image(width:40mm,height:50mm,fit:"contain")
    set figure(numbering:none)
    s("author-biographies")
  }
  if part=="biographies"{bios();return}
  author-front()
  thanks()
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  if has(g("word_count")){block(width:100%,[Word count: #g("word_count")])}
  let method-notes()={
    for (key,label) in (("ethics-statement",[Ethics Statement]),("consent",[Informed Consent]),("trial-registration",[Trial Registration])){
      if has(s(key)){heading(level:2,numbering:none,label);s(key)}
    }
    if has(s("statistical-analysis")){heading(level:2)[Statistical Analysis];s("statistical-analysis")}
  }
  let pieces=s("body").at("children",default:(s("body"),))
  let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Method],[Materials and Methods],[Material and Methods],[Experimental Section],[Experimental],[Materials and methods]))
  if at!=none{
    let stop=range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    let cut=if stop==none{pieces.len()}else{stop}
    capture(pieces.slice(0,cut).join())
    method-notes()
    capture(pieces.slice(cut).join())
  }else{
    capture(s("body"))
    method-notes()
  }
  capture(s("tables"))
  capture(s("figures"))
  sec("competing-interests",[Disclosure])
  if not meta.is_blind{sec("author-contributions",[Author Contributions])}
  sec("data-availability",[Data Availability])
  sec("ai-declaration",[AI Declaration])
  capture(appendix(s("appendix")))
  bib([References],12pt,5.4pt)
  context{
    let items=query(<ff-art>).map(m=>m.value)
    if items.any(x=>x.kind==table){
      pagebreak(weak:true)
      heading(numbering:none)[Tables]
      set footnote.entry(separator:none)
      arts(table,breaks:false)
    }
    if items.any(x=>x.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none)[Figure Legends]
      arts(image,legends:true,breaks:false)
      if has(s("figure-legends")){s("figure-legends")}
    }
    if complete and items.any(x=>x.kind==image){pagebreak(weak:true);heading(numbering:none)[Figures];arts(image)}
  }
  if has(s("supplementary")){
    if complete{pagebreak(weak:true);sec("supplementary",[Supporting Information])}
    else{block(width:100%,[Supporting information is supplied as a separate file.])}
  }
  if not meta.is_blind and has(s("author-biographies")){
    pagebreak(weak:true)
    bios()
  }
  if not meta.is_blind and has(s("cover-letter")){
    if complete{pagebreak(weak:true);cover()}
    else{block(width:100%,[The cover letter is submitted separately.])}
  }
}
