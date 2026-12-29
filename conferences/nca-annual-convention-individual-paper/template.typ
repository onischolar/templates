#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let selected-file=g("document_part",d:"complete")
  let mode=if selected-file=="accepted" {"manuscript"} else {selected-file}
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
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
  if mode=="portal"{
    set par(first-line-indent:0pt)
    title()
    if named{identity()}
    portal()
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
      nodes.slice(0,stop).join()
      heading(level:level+1,numbering:none)[AI use disclosure]
      s("ai-disclosure")
      parbreak()
      nodes.slice(stop).join()
    }else{
      content
      if present("ai-disclosure"){section("Acknowledgments — AI use disclosure","ai-disclosure")}
    }
    if named{
      section("Acknowledgements","acknowledgements")
      section("Funding","funding")
      section("Author contributions","author-contributions")
      section("Conflicts of interest","conflicts")
    }
    refs()
    section("Tables","tables")
    section("Figures","figures")
    appendix()
    if mode=="complete" and (present("program-description") or present("review-description")){pagebreak(weak:true);portal()}
  }
}
