#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots={
    let out=slots
    for (k,safe) in (("consent","consent-blind"), ("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let selected-file=g("document_part",d:"main")
  let mode=selected-file
  let article=if g("article_type",d:"original")=="special"{"SPECIAL ISSUE"}else{"ORIGINAL ARTICLE"}
  let named=not meta.is_blind and mode in ("complete","title","main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}#if has(marks(a)){super(marks(a))}]).join([ | ])
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  let author-data()={
    set text(size:8.5pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    if authors.any(a=>a.at("corresponding",default:false)) or has(g("correspondence_address")) or has(g("correspondence_phone")) or has(g("correspondence_email")){
      block(width:100%,strong("Correspondence"))
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        block(width:100%,[#a.name#if has(a.at("email",default:"")){[, Email: #a.email]}])
      }
      if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      if has(g("correspondence_phone")){block(width:100%,[Telephone: #g("correspondence_phone")])}
      if has(g("correspondence_email")){block(width:100%,[Email: #g("correspondence_email")])}
    }
    if has(s("contact-details")){s("contact-details")}
    if has(s("funding")){block(width:100%,strong("Funding information"));s("funding")}
  }
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  let double=mode in ("complete","main")
  set page(paper:"a4",margin:(x:19mm,top:18mm,bottom:20mm),columns:if double{2}else{1},numbering:"1",number-align:right)
  set columns(gutter:6mm)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.4pt,spacing:2.4pt,justify:true,first-line-indent:(amount:1em,all:true))
  let secsep=[#h(.4em)|#h(.4em)]
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:10pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:10pt,below:6pt)
  show heading.where(level:1):set text(size:12pt)
  show heading: h=>context block(width:100%,sticky:true,[
    #if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location()))#secsep]}
    #if h.level==1{upper(h.body)}else{h.body}
  ])
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4):set text(style:"italic")
  set math.equation(numbering:"(1)")
  show ref: r=>context {
    let e=r.element
    if e!=none and e.func()==math.equation{
      link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else{r}
  }
  // Body notes are parenthetical in the journal's manuscript.
  show footnote: f=>[ (#f.body)]
  show footnote.entry: _=>[]
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show table:set text(size:8.5pt)
  set figure(gap:5pt)
  set figure.caption(separator:secsep)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set text(size:8.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2.4pt)
  show figure.caption:set block(width:100%)
  show figure.caption: c=>context block(width:100%,sticky:c.position==top,align(left,[
    #if c.numbering!=none{
      [#text(weight:"bold",tracking:.5pt,if c.kind==table{"TABLE"}else{"FIGURE"}) #c.counter.display(c.numbering)#secsep]
    }
    #c.body
  ]))
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
  // The journal allows symbol-marked notes beneath a table, not body footnotes.
  let table-note-symbol(n)={
    let symbols=("†","‡","§","¶")
    symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len())+1)
  }
  show: oni-figures.with(layout: parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(6pt,weak:true)}
      counter("etri-table-note").update(0)
      context {
        let start=here()
        {
          show footnote: f=>{
            counter("etri-table-note").step()
            context {
              let mark=table-note-symbol(counter("etri-table-note").get().first())
              [#super(mark)#metadata((mark:mark,body:f.body)) <etri-table-note>]
            }
          }
          parts.body
        }
        if not parts.above{v(6pt,weak:true);parts.captions}
        if parts.note!=none{block(width:100%,above:3pt,align(left,text(size:8.5pt,parts.note)))}
        context {
          for item in query(selector(<etri-table-note>).after(start).before(here())){
            block(width:100%,above:2pt,align(left,text(size:8.5pt,[#super(item.value.mark) #item.value.body])))
          }
        }
      }
    }else{oni-figure-layout(parts)}
  })
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let bib()={
    let b=s("bibliography");let m=s("bib_manual")
    if has(b) or has(m){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:8.5pt,leading:2.4pt,entry-spacing:2.4pt,hanging-indent:15pt)}else{m}
    }
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let children=a.fields().at("children",default:(a,))
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    a;parbreak()
  }
  let title-and-names()={
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    if has(meta.title){
      block(width:100%,text(size:9pt,tracking:1pt,weight:"bold",article))
      block(width:100%,below:10pt,text(size:18pt,weight:"bold",meta.title))
    }
    if authors.len()>0{block(width:100%,below:8pt,text(size:12pt,weight:"bold",names))}
  }
  let abstract()={
    set text(size:9.5pt)
    set par(first-line-indent:0pt,justify:true,leading:2.5pt,spacing:4pt)
    show figure: f=>if mode=="main"{[Figure/table in abstract: move to the manuscript body. Complete review copy retains it.]}else{f}
    show math.equation.where(block:true): e=>if mode=="main"{[Move this display equation into the manuscript body.]}else{e}
    if has(s("abstract")){block(width:100%,strong("Abstract"));s("abstract");parbreak()}
    if terms.len()>0{
      block(width:100%,above:7pt,[#text(size:8.5pt,tracking:1pt,weight:"bold")[KEYWORDS]#linebreak()#terms.join(", ")])
    }
  }
  let front()={
    title-and-names()
    if named and (orgs.len()>0 or authors.len()>0 or has(s("funding"))){
      grid(columns:(.36fr,.64fr),gutter:6mm,align:(left,left),author-data(),block(width:100%,fill:luma(245),inset:8pt,abstract()))
    }else{block(width:100%,fill:luma(245),inset:8pt,abstract())}
  }
  let has-front=has(meta.title) or authors.len()>0 or has(s("abstract")) or terms.len()>0
  if mode=="title"{
    title-and-names()
    author-data()
    if named{
      section("acknowledgements","Acknowledgments")
      section("competing-interests","Conflict of interest statement")
      section("author-contributions","Author contributions")
      section("declaration","Declaration")
      section("ethics-statement","Ethics statement")
      section("author-biographies","Author biographies")
    }
  }
  if double{
    if has-front{
      context {
        if measure(front(),width:172mm).height < 280pt{place(top,scope:"parent",float:true,front())}
        else{
          place(top,scope:"parent",float:true,title-and-names())
          if named{author-data()}
          abstract()
        }
      }
    }
    s("body");parbreak()
    section("tables","Tables")
    section("figures","Figures")
    section("figure-legends","Figure legends")
    if named{
      section("acknowledgements","Acknowledgments")
      section("competing-interests","Conflict of interest statement")
      section("author-contributions","Author contributions")
      section("declaration","Declaration")
      section("ethics-statement","Ethics statement")
    }
    section("data-availability","Data availability statement")
    section("consent","Consent")
    section("ai-declaration","AI disclosure")
    bib()
    if has(s("appendix")){
      if mode=="complete"{appendix()}
      else{block(width:100%,oni-export-notice("Appendices: Submit this separately. Select “Appendix” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立附录”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立附錄」產生檔案。"))}
    }
    if has(s("supporting-information")){
      if mode=="complete"{section("supporting-information","Supporting information")}
      else{block(width:100%,oni-export-notice("Supporting information: Submit this separately. Select “Supporting information” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。"))}
    }
    if named{section("author-biographies","Author biographies")}
  }
  if mode=="appendix"{
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    appendix()
    if has(s("appendix")){bib()}
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    section("supporting-information","Supporting information")
    if has(s("supporting-information")){bib()}
  }
}
