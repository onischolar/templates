#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("ethics-statement", "anonymous-ethics-statement"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic", if lang in ("zh-TW","zh-HK","zh-Hant") { tw } else if code=="zh" { zh } else { en })
  }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none, [], [ ], "")
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  let field(t,k)={if available(k){heading(numbering:none,t);s(k)}}
  let refs(font-size:12pt,lead:10pt,gap:10pt)={
    if available("bibliography") or available("bib_manual") {
      heading(numbering:none)[References]
      if available("bibliography"){render-bib(s("bibliography"),size:font-size,leading:lead,entry-spacing:gap)}
      else{s("bib_manual")}
    }
  }
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let ident()={
    set par(first-line-indent:0pt,justify:false)
    let notes=(s("contact-details"),s("author-note")).filter(has).dedup()
    for (i,a) in authors.enumerate() {
      block(width:100%,sticky:true,[#strong(a.name)#if i==0 and notes.len()>0{footnote(notes.join(parbreak()))}])
      if has(aff(a)){block(aff(a))}
      if has(a.at("email",default:"")){block(a.email)}
    }
    if authors.len()==0 and notes.len()>0{notes.join(parbreak())}
  }
  let appendices(dotted:false)={
    let material=s("appendix")
    if has(material){
      let pieces=if material.has("children"){material.children}else{(material,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>if dotted{numbering("A.1",i+1,n)}else{[#letter#n]})
          set math.equation(numbering:n=>if dotted{[(#numbering("A.1",i+1,n))]}else{[(#letter#n)]})
          set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")})
          show heading.where(level:1): it=>block(width:100%,above:12pt,below:8pt,sticky:true,strong([Appendix #letter#if has(it.body) and it.body!=[Appendix]{[. #it.body]}]))
          if cuts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,end).join()
        }
      }
    }
  }
  let final=mode=="final"
  let preprint=mode=="preprint"
  let review=not final and not preprint
  set text(font:("Palatino",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(x:1.5in,y:1in),numbering:"1",number-align:bottom+center,
    header-ascent:38pt,
    header:{
      set text(size:10pt)
      set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:1pt)
      if final{[Published as a conference paper at COLM 2026]}else if preprint{[Preprint. Under review.]}else{[Under review as a conference paper at COLM 2026]}
      v(3pt)
      line(length:100%,stroke:1.5pt)
    })
  set par(justify:true,first-line-indent:0pt,leading:1pt,spacing:6.5pt)
  set par.line(numbering:n=>text(size:7pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if review and g("review_lines",d:true)
  show figure: set par.line(numbering:none)
  show raw: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading: set par(justify:false,first-line-indent:0pt,leading:2pt)
  show heading: set block(width:100%,above:15pt,below:7pt,sticky:true)
  show heading: set text(size:10pt,weight:"bold")
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(style:"normal")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  show heading.where(level:6): set text(weight:"regular",style:"italic")
  show figure.caption: set block(width:100%,sticky:true)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set figure(gap:6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show raw.where(block:true): oni-raw-block
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10pt)
  set figure(gap:11pt)
  show table:set text(size:10pt)
  show footnote.entry:set text(size:9pt)
  if has(title){block(width:100%,above:7pt,below:24pt,sticky:true,text(size:17pt,weight:"bold",title))}
  {
    set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:4pt)
    if blind{
      block(width:100%,inset:(left:6pt),below:21.6pt,[#strong[Anonymous authors]#linebreak()#strong[Paper under double-blind review]])
    }else{
      ident()
      field("Contact details","contact-details")
      field("Author note","author-note")
    }
  }
  if available("abstract"){
    block(width:100%,sticky:true,above:11pt,below:11pt,align(center,text(size:12pt,weight:"bold")[Abstract]))
    pad(x:.5in,block(width:100%,s("abstract")))
  }
  if available("body"){s("body")}
  field("Ethics Statement","ethics-statement")
  if not blind{field("Acknowledgments","acknowledgements");field("Funding","funding");field("Author contributions","author-contributions");field("Competing interests","conflicts")}
  if not blind{field("Data availability","data-availability")}else if has(s("data-availability")){block(width:100%,oni-export-notice("Data availability statement: Select “Final camera-ready” to review this statement.","数据可用性声明：请选择“录用定稿”查看。","資料可用性聲明：請選擇「錄用定稿」查看。"))}
  refs(font-size:10pt,lead:1pt,gap:6.5pt)
  appendices(dotted:true)
}
