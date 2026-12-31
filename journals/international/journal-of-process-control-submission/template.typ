#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(
    if meta.is_blind and k in ("data-availability",) { k+"-blind" } else { k },
    default: [],
  )
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title:meta.title,author:a.map(x=>x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let sec(k,label)=if has(s(k)){
    heading(numbering:none,outlined:false,level:1,label)
    s(k)
  }
  let bib(label,size,lead)=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false,level:1,label)
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
  let contact() = if not meta.is_blind {
      let val = g("correspondence")
      if has(val) { block(width:100%,val) }
      if has(s("contact-details")) { s("contact-details");parbreak() }
      for x in a {
        if has(x.at("email", default:"")) {
          block(width:100%,x.email)
        }
        if g("include_orcid",d:false) and has(x.at("orcid",default:"")) {
          block(width:100%,text(size:11pt,[#x.name: #x.orcid]))
        }
      }
  }
  let part=g("document_part",d:"preview")
  let main=part in ("main","preview")
  set page(width:210mm,height:280mm,margin:(left:18.1mm,right:18.1mm,top:19.5mm,bottom:18.2mm),columns:if main{2}else{1},numbering:"1",number-align:center)
  set columns(gutter:18pt)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:4pt,justify:true,first-line-indent:(amount:10pt,all:false))
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:3pt,y:3pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=str(counter("export-table-note").get().first())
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
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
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
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:5pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    source-art(render-appendix())
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  let notes=a.filter(x=>has(x.at("note",default:"")))
  let front()={
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    if has(meta.title){block(width:100%,below:10pt,sticky:true,text(size:17pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,text(size:12pt,a.map(x=>{
        let tag=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
        let n=notes.position(v=>v==x)
        let mark=(tag,if x.at("corresponding",default:false){"*"}else{""},if n!=none{str(n+1)}else{""}).filter(v=>v!="").join(",")
        [#x.name#if mark!=""{super(mark)}]
      }).join([, ],last:[ and ])))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:9pt,style:"italic",[#super(numbering("a",i+1)) #u.name]))}
      for x in a{
        let address=x.at("address",default:"")
        if has(address) and not units(x).any(u=>address==u.name){block(width:100%,text(size:9pt,[#x.name: #address]))}
      }
      if not meta.is_blind{contact()}
    }
    if has(s("abstract")) or meta.keywords_list.len()>0{
      v(5pt)
      line(length:100%,stroke:.4pt)
      if meta.keywords_list.len()>0{grid(columns:(25%,1fr),gutter:12pt,align:top,[
        #strong[ARTICLE INFO]
        #v(4pt)
        #if meta.keywords_list.len()>0{emph[Keywords:];for k in meta.keywords_list{block(k)}}
      ],[
        #strong[ABSTRACT]
        #v(4pt)
        #s("abstract")
      ])}else{block(width:100%,[#strong[ABSTRACT] #v(4pt) #s("abstract")])}
      line(length:100%,stroke:.4pt)
    }
  }
  let front-notes()=if not meta.is_blind and notes.len()>0{
    block(height:0pt,above:0pt,below:0pt,{
      for (i,x) in notes.enumerate(){footnote(numbering:_=>"",[#super(str(i+1)) #x.note])}
    })
    counter(footnote).update(0)
  }
  if part=="title-page"{front();front-notes()}
  if main{
    context {
      if measure(front(),width:173.8mm).height>150mm{
        set page(columns:1)
        front()
        pagebreak(weak:true)
        set page(columns:2)
      }else{place(top+left,scope:"parent",float:true,clearance:10pt,block(width:100%,front()))}
    }
    front-notes()
    s("body")
    if not meta.is_blind {sec("funding",[Funding]);sec("author-contributions",[CRediT authorship contribution statement])}
    sec("competing-interests",[Declaration of competing interest])
    sec("data-availability",[Data availability])
    sec("tables",[Tables])
    sec("figures",[Figures])
    render-appendix()
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    bib([References],9pt,3.6pt)
    if part == "main" {
      if has(s("highlights")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Highlights: Not included in this submission — export Document output → Highlights.]))
      }
      if has(s("graphical-abstract")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Graphical abstract: Not included in this submission — export Document output → Graphical abstract.]))
      }
      if has(s("supplementary")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary material: Not included in this submission — export Document output → Supplementary material.]))
      }
      if has(s("figure-legends")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Figure captions: Not included in this submission — export Document output → Separate figure captions.]))
      }
      if not meta.is_blind and has(s("author-biographies")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Author biographies: Not included in this submission — export Document output → Separate biographies.]))
      }
    }
  }
  if part=="highlights" or (part=="preview" and has(s("highlights"))) {
    if part=="preview"{pagebreak(weak:true);set page(columns:1)}
    sec("highlights",[Highlights])
  }
  if part=="graphical-abstract" {
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    show figure:it=>it.body
    s("graphical-abstract")
  }else if part=="preview" and has(s("graphical-abstract")){
    pagebreak(weak:true)
    set page(columns:1)
    sec("graphical-abstract",[Graphical abstract])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true);set page(columns:1)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],9pt,3.6pt)}
  }
  if part=="preview" and has(s("figure-legends")){
    pagebreak(weak:true)
    set page(columns:1)
    sec("figure-legends",[Figure captions])
  }
  if not meta.is_blind and (part=="biographies" or (part=="preview" and has(s("author-biographies")))) {
    if part=="preview"{pagebreak(weak:true);set page(columns:1)}
    sec("author-biographies",[Author biographies])
  }
}
