#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let selected-file=g("document_part",d:"complete")
  let mode=if selected-file=="accepted" {"manuscript"} else if selected-file=="named" {"complete"} else {selected-file}
  let apa-layout=g("apa_layout",d:false)
  show: oni-academic-defaults.with(quote-inset: if apa-layout{(left:.5in)}else{(x:2em)})
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  let block-level=heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)).or(heading.where(level:6))
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true) if not apa-layout
  show heading:set par(first-line-indent:0pt) if not apa-layout
  show block-level:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show block-level:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:4):it=>if apa-layout{[#strong[#it.body.]#h(.3em)]}else{it}
  show heading.where(level:5):it=>if apa-layout{[#strong[#emph[#it.body.]]#h(.3em)]}else{it}
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:if apa-layout{top}else{bottom})
  show figure.caption:it=>if apa-layout{context block(width:100%,sticky:true,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)]))}else{it}
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let body-format(c)=if apa-layout{oni-run-in-headings(c,levels:(4,5))}else{c}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("Correspondence","contact-details")
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let portal()={
    heading[Convention Central descriptions]
    section("Online program description (75 words maximum)","program-description")
    section("Full reviewer description (250 words maximum)","review-description")
    if meta.keywords_list.len()>0{block([*Keywords (three):* #meta.keywords_list.join("; ")])}
  }
  let omitted-draft()=if (
    present("body") or present("appendix") or present("figures") or present("tables")
    or present("bibliography") or present("bib_manual")
  ){notice([The manuscript and its additional material remain in the complete checking copy.],[正文与其余材料保留在完整核对稿中。],[正文與其餘材料保留在完整核對稿中。])}
  if mode=="abstract"{
    set par(first-line-indent:0pt)
    title()
    if named{identity()}
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    omitted-draft()
  }else if mode=="portal"{
    set par(first-line-indent:0pt)
    title()
    if named{identity()}
    portal()
    omitted-draft()
  }else{
    title()
    if named{identity()}
    if mode=="complete"{
      notice([#g("page_limit",d:"25")-page limit according to the chosen unit’s call. The title page, abstract, notes, tables, figures, references and appendices are excluded. Enable anonymous review and select Paper for submission when uploading.],[根据所选分会的投稿要求核对篇幅上限；封面、摘要、注释、图表、参考文献及附录不计。上传时选择论文投稿稿并启用匿名。],[依所選分會投稿規定核對篇幅；封面、摘要、註釋、圖表、參考文獻及附錄不計。上傳時選擇論文投稿稿並啟用匿名。])
    }
    if present("abstract"){section("Abstract","abstract")}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    let content=s("body")
    let nodes=if has(content){content.at("children",default:(content,))}else{()}
    let method=nodes.position(n=>n.func()==heading and lower(str(n.body.at("text",default:""))) in ("method","methods","materials and methods","methodology"))
    if method!=none and present("ai-disclosure"){
      let level=nodes.at(method).at("depth",default:1)
      let end=nodes.slice(method+1).position(n=>n.func()==heading and n.at("depth",default:1)<=level)
      let stop=if end==none{nodes.len()}else{method+1+end}
      body-format(nodes.slice(0,stop).join())
      heading(level:level+1,numbering:none)[AI use disclosure]
      s("ai-disclosure")
      parbreak()
      body-format(nodes.slice(stop).join())
    }else{
      if has(content){body-format(content)}
      if present("ai-disclosure"){section("Acknowledgments — AI use disclosure","ai-disclosure")}
    }
    if named{
      section("Acknowledgements","acknowledgements")
      section("Funding","funding")
      section("Author contributions","author-contributions")
      section("Conflicts of interest","conflicts")
      section("Data availability","data-availability")
      section("Author note","author-note")
    }
    refs()
    section("Tables","tables")
    section("Figures","figures")
    appendix()
    if mode=="complete" and (present("program-description") or present("review-description")){pagebreak(weak:true);portal()}
  }
}
