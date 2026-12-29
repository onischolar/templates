#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let keyword-notice(en,zh,tw)=block(width:100%,above:6pt,text(style:"italic",if meta.at("lang",default:"en-US") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}))
  let keyword-values=(meta.keywords_list+meta.keywords_en_list).dedup()
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic", if lang in ("zh-TW","zh-HK","zh-Hant") { tw } else if code=="zh" { zh } else { en })
  }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let available(k)=has(s(k))
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let authors=if meta.is_blind{()}else{meta.authors}
  let final-stage=g("submission_stage")=="final"
  let describe-a(a)={
    strong(a.name)
    for field in (aff(a),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:"")){if has(field){linebreak();field}}
  }
  let section(c,k)={
    if available(k){heading(numbering:none,c);s(k);parbreak()}
  }
  let refs(lead:15.6pt,gap:15.6pt)={
    if available("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:gap)
    }
  }
  let first-title(..args)={
    let c=args.pos().first(default:meta.title)
    if has(c){block(width:100%,above:0pt,below:12pt,sticky:true,align(center,strong(c)))}
  }
  let flow(x,levels:())={
    if has(x){if levels.len()>0{oni-run-in-headings(x,levels:levels)}else{x}}
  }
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:1):set block(width:100%,above:18pt,below:6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:18pt,below:6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:18pt,below:6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set block(width:100%,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set text(size:11pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block

  let selected-file=g("output_part",d:"manuscript")

  let part=selected-file
  let named=not meta.is_blind and part in ("title","manuscript")
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:if named{authors.map(a=>a.name)}else{()})
  set page(numbering:if part=="title"{none}else{"1"},number-align:bottom+center)
  if part=="title"{
    set par(first-line-indent:0pt)
    first-title()
    for a in if named{authors}else{()}{describe-a(a);parbreak()}
    if named{
      if has(g("running_title")){[Running title: #g("running_title")];parbreak()}
      section([Acknowledgment],"acknowledgements")
      heading(numbering:none)[Financial Conflict of Interest]
      if available("conflicts"){s("conflicts")}
      else if g("coi_status")=="none"{[The authors have no conflicts of interest related to this research.]}
      section([Other Disclaimers],"author-note")
      section([Data Availability Statement],"data-availability")
      if has(g("jel")){[JEL Classifications: #g("jel")];parbreak()}
      if keyword-values.len()>0{[Keywords: #keyword-values.join(", ")];parbreak()}
      if has(g("supplement_note")){g("supplement_note")}
    }
    return
  }
  show heading.where(level:1):set heading(numbering:(..n)=>numbering("I.",n.pos().first()))
  show heading.where(level:1):h=>context{
    let num=if h.numbering==none{[]}else{[ #counter(heading).display(h.numbering) ]}
    block(width:100%,above:18pt,below:6pt,sticky:true,align(center,strong([#num#upper(h.body)])))
  }
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):h=>strong([#lower(h.body). ])
  show heading.where(level:5):h=>strong([#lower(h.body). ])
  show heading.where(level:6):h=>strong([#lower(h.body). ])
  let graphic-alt(c, panel-caption:"")={
    if c==none{return ()}
    if c.func()==image{
      let v=c.at("alt",default:none)
      return (if v==panel-caption{none}else{v},)
    }
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    let local-caption=panel-caption
    if c.func()==align and c.has("body"){
      let values=c.body.at("children",default:())
      if values.any(v=>v.func()==image){
        let blocks=values.filter(v=>v.func()==block)
        if blocks.len()>0{local-caption=number-text(blocks.first().body).replace(regex("^\([a-z]\)\s*"),"")}
      }
    }
    children.map(x=>graphic-alt(x,panel-caption:local-caption)).flatten()
  }
  let alt-line(body,caption)=if final-stage{
    let values=graphic-alt(body)
    let cap=if caption==none{""}else{number-text(caption)}
    let missing(x)=x==none or x=="" or x==cap
    let supplied=values.filter(x=>not missing(x)).dedup()
    if supplied.len()>0{block([\[Alt-Text\] #supplied.join("; ")])}
    if values.len()==0 or values.any(missing){block([\[Alt-Text\] Add an accessibility description for each graphic.])}
  }
  if part=="online"{
    show figure.where(kind:image):f=>{f;alt-line(f.body,if f.caption==none{none}else{f.caption.body})}
    first-title([Online Appendix])
    first-title()
    if available("supplement"){flow(s("supplement"),levels:(4,5,6))}
    else{flow(s("body"),levels:(4,5,6));if available("appendix"){s("appendix")}}
    refs()
    return
  }
  first-title()
  if named{for a in authors{describe-a(a);parbreak()}}
  if available("abstract"){[#strong[ABSTRACT:] #s("abstract")];parbreak()}
  heading(numbering:none)[Declaration of Generative AI and AI-Assisted Technologies in the Writing Process]
  let ai-key=if meta.is_blind or not available("ai-disclosure"){"ai-disclosure-blind"}else{"ai-disclosure"}
  if available(ai-key){s(ai-key)}
  else if g("ai_status")=="none"{[The authors did not use generative AI or AI-assisted technologies in the writing process.]}

  if g("abstract_layout")=="separate" and available("abstract") and available("body"){pagebreak(weak:true)}
  let markers=false

  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let flabel(f)=numbering(f.numbering,fnum(f))
  let dest(k,n)=label("final-display-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  show ref:r=>context{
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<deferred-display>).any(x=>x.value.origin==f.location()){
      let name=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(f.kind,fnum(f)),[#if name!=none{[#name ]}#flabel(f)])
    }else{r}
  }
  let mark(f)=context{
    let parts=oni-parts(f)
    if parts==none{return f}
    let n=fnum(f)
    if markers{
      block(width:100%,above:12pt,below:12pt,align(center,link(dest(f.kind,n),[Insert #f.supplement #flabel(f) about here])))
    }
    [#metadata((origin:f.location(),kind:f.kind,n:n,lab:flabel(f),body:parts.body,title:parts.title,translated:parts.translated,note:parts.note,supplement:f.supplement))<deferred-display>]
  }
  let deferred(k)=context{
    for (i,item) in query(<deferred-display>).map(x=>x.value).filter(x=>x.kind==k).enumerate(){
      if not final-stage or k!=image or i==0{pagebreak(weak:true)}
      let content-caption=if item.title==none{none}else{[ #item.title ]}
      if content-caption!=none{
        block(width:100%,above:if final-stage and k==image and i>0{9pt}else{0pt},below:7pt,sticky:true,align(center,strong([#item.supplement #item.lab])))
        block(width:100%,below:7pt,sticky:true,align(center,item.title))
      }
      [#metadata(none)#dest(k,item.n)]
      if k!=image or not final-stage{item.body}
      if k==image{alt-line(item.body,item.title)}
      if item.translated!=none{block(above:6pt,item.translated)}
      if item.note!=none{block(above:5pt,text(size:10pt,item.note))}
    }
  }

  {
    show figure.where(kind:image):set figure(alt:"See the figure after the references.")
    show figure.where(kind:table):set figure(alt:"See the table after the references.")
    show figure.where(kind:image):mark
    show figure.where(kind:table):mark
    flow(s("body"),levels:(4,5,6))
  }
  refs()
  deferred(image)
  deferred(table)
  if available("appendix"){
    pagebreak(weak:true)
    heading(numbering:none)[APPENDIX]
    show figure.where(kind:image):f=>{f;alt-line(f.body,if f.caption==none{none}else{f.caption.body})}
    flow(s("appendix"),levels:(4,5,6))
  }
  if available("supplement"){block(width:100%,oni-export-notice("Online appendix supplied separately.","网络附录另交。","網路附錄另交。"))}
  if part=="manuscript" and available("data-availability") {block(width:100%,oni-export-notice("Data availability statement is provided on the separate title page.","数据可用性声明另附于独立题名页。","資料可用性聲明：請選擇「獨立標題頁」匯出。"))}

  if part=="manuscript" and keyword-values.len()>0 {keyword-notice("Keywords are provided on the final title page.","关键词列于录用稿题名页。","關鍵詞屬於錄用稿題名頁，請選擇「獨立標題頁」匯出。")}
}
