#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","funding","author-contributions","ethics-statement","consent","ai-declaration","ai-research","supplementary-statement") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:14pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:7pt,spacing:7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"normal")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:7pt,spacing:7pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:7pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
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
    }else if p.kind==image{p.words;align(center,p.body);p.captions;if p.note!=none{p.note};p.footnotes}else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false, artwork:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and not artwork{block(width:100%,above:6pt,caption)}
      if artwork and x.n!=none{block(width:100%,above:6pt,[#x.supplement #x.n])}
      if not artwork and x.translated!=none{block(x.translated)}
      if not artwork and x.note!=none{block(x.note)}
      if not legends and not artwork{x.footnotes}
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
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let target=g("target_journal",d:"els")
  let fia=target in ("fia","frures","grares")
  let si-heading=if fia{[Supplementary Information]}else{[Supplementary Material]}
  let part=g("document_part",d:"main")
  let phase=g("submission_stage",d:"initial")
  let revised=phase=="revision"
  let lines=g("line_number_mode",d:"auto")
  let numbered=lines!="off"
  let acknowledgments()=if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
  let title-page()=author-front()
  let supplement()={
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
    render-appendix()
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    sec("supplementary",[Supplementary Material])
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{if not meta.is_blind{author-front();sec("cover-letter",[Cover letter]);sec("cover-highlights",[Highlights])};return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part=="supplement"{supplement();return}
  if part in ("figures","tables","captions"){
    for c in (s("body"),s("tables"),s("figures")){source-art(c)}
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:6pt) if numbered
  author-front()
  {
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    counter(heading).update(0)
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let separate=revised and part!="complete"
        if separate{pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])}
        if not separate{f}
        else{block([#f.supplement #n #if f.kind==table{[is supplied in a separate table file.]}else{[is supplied separately.]}])}
      }
      else{f}
    }
    let b=s("body");let ns=if has(b){b.at("children",default:(b,))}else{()}
    let method=ns.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","material and methods","methodology"))
    let method-last()=if has(s("ai-research")){heading(level:2,numbering:none,[Use of AI in research]);s("ai-research")}
    if method!=none{let next=ns.slice(method+1).position(e=>e.func()==heading and e.depth==1);let stop=if next==none{ns.len()}else{method+1+next};ns.slice(0,stop).join();method-last();ns.slice(stop).join()}
    else{ns.join();if has(s("ai-research")){heading(numbering:none,[Methods]);method-last()}}
    s("tables");s("figures")
  }
  if fia and not meta.is_blind and not has(s("author-contributions")){heading(numbering:none)[Author Contributions]}else{sec("author-contributions",[Author Contributions])}
  if target in ("opr","tihort") or fia {
    if (not meta.is_blind and (has(s("acknowledgements")) or fia)) or has(s("funding")) {
      heading(numbering:none,[Acknowledgments])
      if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")}
      if has(s("funding")){parbreak();s("funding")}
    }
  } else {acknowledgments()}
  sec("ethics-statement",[Ethics Statement]);sec("consent",[Consent])
  if target not in ("opr","tihort") and not fia{sec("funding",[Funding])}
  if fia and not meta.is_blind and not has(s("competing-interests")){heading(numbering:none)[Conflict of Interest]}else{sec("competing-interests",[Conflict of Interest])}
  if fia and not meta.is_blind and not has(s("data-availability")){heading(numbering:none)[Data Availability]}else{sec("data-availability",[Data Availability])}
  sec("ai-declaration",[Declaration of AI-assisted writing])
  if has(s("supplementary-statement")){sec("supplementary-statement",si-heading)}
  else if has(s("appendix")) or has(s("supplementary")){heading(numbering:none,si-heading);[Supplementary material is provided #if revised and part!="complete"{[as a separate file]}else{[after the references]}.]}
  bib([References],12pt,7pt)
  context if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
    heading(numbering:none,[Figure captions]);s("figure-legends");separate-art(image,legends:true)
  }
  set par.line(numbering:none)
  if part=="complete" or not revised{
    if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supplement()}
    if part=="complete" and not meta.is_blind{sec("cover-letter",[Cover letter]);sec("cover-highlights",[Highlights]);sec("reviewer-response",[Response to reviewers])}
    if not fia and part!="complete" and not meta.is_blind and (has(s("cover-letter")) or has(s("cover-highlights"))){block([Cover letter material is supplied in a separate file.])}
    if not fia and part!="complete" and not meta.is_blind and has(s("reviewer-response")){block([Response to reviewers is supplied separately.])}
  }else{
    if not fia and not meta.is_blind and (has(s("cover-letter")) or has(s("cover-highlights"))){block([Cover letter material is supplied in a separate file.])}
    if not fia and not meta.is_blind and has(s("reviewer-response")){block([Response to reviewers is supplied separately.])}
  }
}
