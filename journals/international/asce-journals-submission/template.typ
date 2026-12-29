#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let complete=get("document_output")=="complete"
  let authors=if meta.is_blind{()}else{meta.authors}
  let author-units(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup()
  let author-info(a)={
    let values=(
      a.at("role",default:""),
      a.at("department",default:""),
      ..author-units(a),
      a.at("location",default:"")
    ).filter(x=>x not in ("",none)).dedup()
    if values.len()==0{""}else{values.join(", ")}
  }
  let affiliated=authors.enumerate().filter(((i,a))=>author-info(a)!="" or a.at("email",default:"") not in ("",none))
  let names=authors.enumerate().map(((i,a))=>{
    let n=affiliated.position(x=>x.first()==i)
    [#a.name#if n!=none{super(str(n+1))}]
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  let tag=if meta.is_blind{""}else{get("footer_surname")}
  let date=get("submission_date")
  let record=(tag,date).filter(x=>x!="").join(", ")
  set page(paper:"us-letter",margin:1in,header:none,footer-descent:19pt,numbering:none,
    footer:context {
      set text(font:latin-serif,size:12pt)
      grid(columns:(1fr,auto,1fr),[],str(counter(page).get().first()),align(right,record))
    })
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:17.6pt,leading:11.9pt,spacing:11.9pt,justify:true)
  set par.line(numbering:if get("omit_line_numbers")==true{none}else{n=>text(font:latin-sans,size:6pt,str(n))},number-margin:left,number-clearance:21.6pt,number-align:right,numbering-scope:"document")
  let front(b,size,lead,space,bold:false)=block(width:100%,above:space,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,text(b,size:size,weight:if bold{"bold"}else{"regular"}))
  })
  v(28pt)
  front(meta.title,14.4pt,15.2pt,0pt,bold:true)
  if names.len()>0{
    let byline=if names.len()==1{names.first()}else{names.slice(0,-1).join([, ])+[ and ]+names.last()}
    front(byline,12pt,11.9pt,25pt)
    if affiliated.len()>0{
      let lines=affiliated.enumerate().map(((j,entry))=>{
        let a=entry.last()
        let info=author-info(a)
        let email=a.at("email",default:"")
        [#super(str(j+1))#info#if a.name==get("corresponding_author"){if info!=""{[. ]};[Corresponding author]}#if email not in ("",none){if info!="" or a.name==get("corresponding_author"){[. ]};[Email: #link("mailto:"+email,email)]}]
      })
      front(lines.join(linebreak()),12pt,11.9pt,13pt)
    }
  }
  set heading(numbering:none)
  show heading:set block(above:13pt,below:9pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):e=>block(width:100%,sticky:true,text(upper(e.body),font:latin-sans,size:12pt,weight:"bold"))
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  set figure(gap:7pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  show figure:set par.line(numbering:none)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption.where(position:top):set text(weight:"bold")
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set par.line(numbering:none)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:4pt)
  let ruled-table(t)={
    if t.func()!=table{return t}
    let (children,..fields)=t.fields()
    let hs=children.at(0,default:none)
    if hs!=none and hs.func()==table.header and not children.any(k=>k.func()==table.hline or k.func()==table.footer){
      let (children:cells,..header-fields)=hs.fields()
      table(..fields,stroke:none,table.header(..header-fields,table.hline(stroke:.8pt),..cells,table.hline(stroke:.5pt)),..children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show figure.where(kind:table):it=>{
    let p=oni-parts(it)
    if p==none{return it}
    set par(first-line-indent:0pt)
    set par.line(numbering:none)
    p.words
    p.captions
    v(figure.gap,weak:true)
    align(center,ruled-table(p.body))
    if p.note!=none{block(above:.35em,align(left,text(size:.85em,p.note)))}
    p.footnotes
  }
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right)
  let has(x)=x not in (none,[],[ ],"")
  let art-item(f,notice:true)=context {
    let p=oni-parts(f)
    let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none {f.body}else{p.body},title:if p!=none {p.title}else if f.caption!=none {f.caption.body},translated:if p!=none {p.translated},note:if p!=none {p.note},footnotes:if p!=none {p.footnotes})
    pdf.artifact([#metadata(item)<asce-artwork>])
    if notice {block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==table{[appears at the end of the manuscript.]}else{[is supplied separately; its caption appears at the end.]}])}
  }
  let collect(doc,notice:true)={
    if complete {doc}
    else {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>art-item(f,notice:notice)
      show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<asce-artwork>#if notice{block(width:100%,[The following table appears at the end of the manuscript.])}])
      doc
    }
  }
  let replay(kind)=context{
    let items=query(<asce-artwork>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if kind==table {pagebreak(weak:true)}
      let cap=if has(x.title) or has(x.num) {block(width:100%,sticky:kind==table,above:8pt,below:5pt)[#if has(x.supplement){x.supplement;[ ]}#if has(x.num){x.num;[. ]}#x.title]}
      if kind==table {text(weight:"bold",cap)}else{cap}
      if has(x.translated){x.translated}
      if kind==table{
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
        set par.line(numbering:none)
        align(center,ruled-table(x.body))
      }
      if has(x.note){x.note}
      if has(x.footnotes){x.footnotes}
    }
  }
  if "abstract" in slots{v(25pt);heading[Abstract];collect(slots.abstract)}
  if get("practical_applications")!=""{heading[Practical Applications];get("practical_applications");parbreak()}
  collect(slots.body)
  if "appendix" in slots{
    counter(heading).update(0)
    set heading(numbering:"I")
    show heading.where(level:1):h=>{
      let no=context{
        let n=counter(heading).get().first()
        let all=query(heading.where(level:1)).filter(x=>x.numbering=="I")
        if all.len()>1{[ #numbering("I",n)]}else{[]}
      }
      block(width:100%,sticky:true,[
        #text([APPENDIX#no],font:latin-sans,weight:"bold")
        #linebreak()
        #h.body
      ])
    }
    collect(slots.appendix)
  }
  let data=if meta.is_blind{get("anonymous_data_availability")}else{get("data_availability")}
  let data-slot=slots.at(if meta.is_blind{"anonymous-data-availability"}else{"data-availability"},default:none)
  heading[Data Availability Statement]
  if data!=""{data;parbreak()}
  if data-slot not in (none,[],[ ]) {data-slot;parbreak()}
  heading[Competing Interests Statement]
  let competing=slots.at(if meta.is_blind{"anonymous-competing-interests"}else{"competing-interests"},default:none)
  if has(competing){competing;parbreak()}
  if not meta.is_blind and ("acknowledgements" in slots or get("funding")!=""){
    heading[Acknowledgments]
    if "acknowledgements" in slots{slots.acknowledgements}
    if get("funding")!=""{parbreak();get("funding")}
  }
  let disclaimer=if meta.is_blind{get("anonymous_disclaimer")}else{get("disclaimer")}
  if disclaimer!=""{heading[Disclaimer];disclaimer;parbreak()}
  if get("notation")!=""{heading[Notation];[The following symbols are used in this paper:];parbreak();get("notation");parbreak()}
  if get("supplemental_materials")!=""{heading[Supplemental Materials];get("supplemental_materials");parbreak()}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading[References]
    render-bib(slots.bibliography,size:12pt,leading:11.9pt,entry-spacing:11.9pt)
  }
  if has(slots.at("figures",default:none)){collect(slots.figures,notice:false)}
  if has(slots.at("tables",default:none)){collect(slots.tables,notice:false)}
  if not complete{
    context if query(<asce-artwork>).any(m=>m.value.kind==image) or has(slots.at("figure-legends",default:none)){
      heading[Figure Captions]
      replay(image)
      if has(slots.at("figure-legends",default:none)){slots.figure-legends}
    }
    replay(table)
  }else if has(slots.at("figure-legends",default:none)){heading[Figure Captions];slots.figure-legends}
}
