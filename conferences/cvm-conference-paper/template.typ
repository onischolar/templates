#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let value(k,d:"") = meta.at(k,default:d)
  let supplied(k) = slots.at(k,default:none) not in (none,[],[ ],"")
  let part(k) = slots.at(k,default:[])
  let review = value("paper_stage",d:"review") == "review"
  let file = value("export_file",d:"paper")
  let separate = file=="supplement"
  let complete = file=="complete"
  let blind = meta.is_blind
  let people = if blind {()} else {meta.authors}
  let paper-id = value("paper_id")
  let col-gap = 22.5pt
  let lead = 2pt
  let present(x)=x not in (none,"",[],[ ],())
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12pt,all:true),leading:lead,spacing:lead,justify:true)
  // CVM's review ruler is a fixed margin scale rather than line labels attached to particular paragraphs.
  let ruler(start)={
    set text(size:10pt,fill:luma(40%))
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    for i in range(54) {
      block(width:20pt,height:12pt,above:0pt,below:0pt,align(right,("0"*calc.max(0,3-str(start+i+1).len())+str(start+i+1))))
    }
  }
  let rulers = context {
    if review and not separate {
      let start=(counter(page).get().first()-1)*108 - 1
      pdf.artifact({
        place(top+left,dx:11pt,dy:69pt,ruler(start))
        place(top+right,dx:-18pt,dy:69pt,ruler(start+54))
      })
    }
  }
  set page(paper:"us-letter",margin:(left:50.1pt,right:66.9pt,top:72pt,bottom:81pt),
    columns:if separate{1}else{2},
    background:rulers,
    header-ascent:27.5pt,
    header:if review and not separate and present(paper-id) {
      text(size:10pt,weight:"bold",[CVM PAPER ID: #paper-id.])
    }else{none},
    footer-descent:25pt,
    footer:if review and not separate {context align(center,text(size:10pt,counter(page).display("1")))}else{none})
  set columns(gutter:col-gap)
  set heading(numbering:"1.1.",supplement:[Section])
  show heading: set text(font:latin-sans,size:9pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show heading: set block(above:8pt,below:4pt,sticky:true)
  show heading.where(level:1): set text(size:11pt)
  show heading.where(level:2): set text(size:9pt)
  show heading.where(level:3): set text(size:9pt)
  show heading.where(level:4): set text(size:9pt)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:[. ],position:bottom)
  show figure.caption: set text(size:9pt)
  show figure.caption: set block(width:100%,above:4pt)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure.caption: set align(center)
  show figure: set block(above:5pt,below:5pt)
  show table.cell: set text(size:9pt)
  show table.cell: set par(first-line-indent:0pt,leading:2pt)
  show table.cell: set align(left+top)
  set table(inset:3pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set math.equation(numbering:"(1)")
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(leading:2pt,first-line-indent:0pt)
  show raw.where(block:true):oni-raw-block
  let titleblock()=block(width:100%,above:18pt,below:20pt,{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    v(18pt)
    align(center,text(size:14.4pt,weight:"bold",meta.title))
    if blind {
      v(20pt)
      align(center,text(size:12pt)[Anonymous CVM submission])
    }else if people.len()>0{
      v(20pt)
      let authorcell(a)=block(width:100%,{
        set text(size:12pt)
        set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
        align(center,a.name)
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="")
        for u in units {align(center,u)}
        if present(a.at("address",default:"")){align(center,a.address)}
        if present(a.at("email",default:"")){align(center,text(size:9pt,a.email))}
      })
      for group in people.chunks(3) {
        grid(columns:group.len()*(1fr,),column-gutter:12pt,align:center+top,..group.map(authorcell))
      }
    }
    if review and present(paper-id){
      v(14pt)
      align(center,text(size:12pt,[Paper ID #paper-id]))
    }
    v(15pt)
  })
  let refs()={
    let auto-bib=slots.at("bibliography",default:none)
    let manual=slots.at("bib_manual",default:none)
    if present(auto-bib) or present(manual) {
      heading(numbering:none)[References]
      if present(auto-bib) {render-bib(auto-bib,size:9pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
      else {set text(size:9pt);manual}
    }
  }
  let declaration(label,key)=if supplied(key){heading(numbering:none,label);part(key)}
  let appendices()=if supplied("appendix"){
    counter(heading).update(0)
    let doc=part("appendix")
    let nodes=doc.at("children",default:(doc,))
    let has-head=nodes.any(n=>n.func()==heading and n.depth==1)
    set heading(numbering:"A.1.",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,above:8pt,below:4pt,
      [Appendix #numbering("A",counter(heading).at(h.location()).first())#if h.body!=[Appendix] and h.body!=[]{[: #h.body]}])
    if not has-head {heading(level:1)[Appendix]}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    let appno(n)=[#numbering("A",calc.max(1,counter(heading).get().first())).#n]
    set figure(numbering:appno)
    set math.equation(numbering:n=>[(#appno(n))])
    doc
  }
  if separate {
    set par(first-line-indent:0pt)
    align(center,text(size:14.4pt,weight:"bold")[Supplementary material])
    align(center,meta.title)
    part("supplement")
    if supplied("supplementary-references"){heading(numbering:none)[Supplementary references];part("supplementary-references")}
    return
  }
  place(top,scope:"parent",float:true,titleblock())
  if supplied("abstract"){
    block(width:100%,above:0pt,below:9pt,{
      align(center,text(font:latin-sans,size:11pt,weight:"bold")[Abstract])
      v(6pt)
      set text(weight:"bold")
      part("abstract")
    })
  }
  if meta.keywords_list.len()>0 {
    block(width:100%,below:5pt,text(weight:"bold",style:"italic",[Keywords: #meta.keywords_list.join(", ")]))
  }
  part("body")
  for k in ("figures","tables") {if supplied(k){part(k)}}
  if not blind {
    declaration([Acknowledgements],"acknowledgements")
    declaration([Funding],"funding")
    declaration([Author contributions],"author-contributions")
    declaration([Data availability],"data-availability")
  }else{declaration([Data availability],"anonymous-data-availability")}
  declaration([AI disclosure],"ai-disclosure")
  refs()
  appendices()
  if supplied("supplement") or supplied("supplementary-references") {
    if complete {
      heading(numbering:none)[Supplementary material]
      part("supplement")
      declaration([Supplementary references],"supplementary-references")
    }else{
      block(width:100%,above:8pt,text(style:"italic",if meta.lang_code=="zh" {
        if value("lang") in ("zh-TW","zh-HK","zh-Hant"){[補充資料需另交。選擇「補充資料」查看及匯出。]}else{[补充材料需另交。选择「补充材料」查看及导出。]}
      }else{[Supplementary material is submitted separately. Choose Supplementary material to view or export it.]}))
    }
  }
}
