#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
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
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      if has(aff(a)){block(aff(a))}
      if has(a.at("email",default:"")){block(a.email)}
    }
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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set par(first-line-indent:0pt,justify:false,leading:10pt)
  show heading.where(level:1): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set par(first-line-indent:0pt,justify:false,leading:10pt)
  show heading.where(level:2): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3): set par(first-line-indent:0pt,justify:false,leading:10pt)
  show heading.where(level:3): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6): set par(first-line-indent:0pt,justify:false,leading:10pt)
  show heading.where(level:6): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set align(left)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5): it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:6): set text(weight:"regular",style:"italic")
  show figure.caption: set block(width:100%,sticky:true)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set figure(gap:6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show raw.where(block:true): oni-raw-block
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption: it=>context block(width:100%,sticky:true,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)]))
  let first-title()={if has(title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(title)))}}
  first-title()
  if not blind{ident()}
  if available("abstract") {
    if mode!="abstract"{pagebreak(weak:true)}
    heading(numbering:none)[Abstract]
    {set par(first-line-indent:0pt);s("abstract")}
    if meta.keywords_list.len()>0 {block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  if mode!="abstract"{
    if available("body") and available("abstract"){pagebreak(weak:true);first-title()}
    if available("body"){oni-run-in-headings(s("body"),levels:(4,5))}
    if not blind{field("Acknowledgements","acknowledgements");field("Funding","funding");field("Author contributions","author-contributions");field("Competing interests","conflicts");field("Contact details","contact-details");field("Data availability","data-availability");field("Author note","author-note")}
    if available("bibliography") or available("bib_manual"){pagebreak(weak:true);refs(lead:15.6pt,gap:15.6pt)}
    if available("appendix"){pagebreak(weak:true);appendices()}
  } else if available("appendix") or available("body") or available("bibliography") {
    block(width:100%,above:6pt,text(style:"italic")[The full paper is not included in the Separate abstract export. Use Anonymous submission or Named complete review copy to inspect the body, figures, references and appendix.])
  }
  if mode=="manuscript" and has(s("data-availability")) {block(width:100%,oni-export-notice("Data availability statement: Select “Named complete review copy” to review it.","数据可用性声明：请选择“具名完整核对稿”查看。","資料可用性聲明：請選擇「具名完整核對稿」查看。"))}

}
