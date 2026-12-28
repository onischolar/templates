#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind { (("data-availability", meta.at("anonymous_data_availability", default: "")), ("consent", meta.at("anonymous_consent", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"complete")
  let named=not meta.is_blind and mode in ("complete","author-info","cover","main")
  let type-name=g("article_type",d:"regular")
  let article=("regular":"Original Article","review":"Review","case":"Case Report","technical":"Technical Procedure","letter":"Letter to the Editor").at(type-name,default:"Original Article")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:25mm),numbering:"1",number-align:center+bottom)
  let body-size=12pt
  let lead=body-size*1.3
  set text(font:("Times New Roman",)+latin-serif,size:body-size,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:body-size)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:lead+2.4pt,below:lead)
  show heading.where(level:1):set text(size:body-size)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:body-size,style:"italic")
  
  set math.equation(numbering:"(1)",supplement:[Eq.])
  // A fixed equation format can be rendered directly; dynamic numbering is resolved at the target by the engine.
  show ref: r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering=="(1)"{
      link(e.location(),[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:8pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  // The journal accepts continuous word-processor footnotes.
  show footnote.entry: f=>context{
    if not query(<journal-table-note>).any(item=>item.value.loc==f.note.location()){f}
  }
  show: oni-figures.with(layout: parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(6pt,weak:true)}
      counter("journal-table-note").update(0)
      context {
        let start=here()
        {
          show footnote: f=>{
            counter("journal-table-note").step()
            context {
              let note-index=counter("journal-table-note").get().first() - 1
              let symbols=("*","†","‡","§","∥","¶")
              let mark=symbols.at(calc.rem(note-index,symbols.len()))*(calc.floor(note-index/symbols.len())+1)
              [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body)) <journal-table-note>]
            }
          }
          parts.body
        }
        if not parts.above{v(6pt,weak:true);parts.captions}
        if parts.note!=none{block(width:100%,above:4pt,align(left,parts.note))}
        context {
          for item in query(selector(<journal-table-note>).after(start).before(here())){
            block(width:100%,above:4pt,align(left,[#super(item.value.mark) #item.value.body]))
          }
        }
      }
    }else{
      oni-figure-layout(parts)

    }
  })
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let bib()={
    let b=s("bibliography");let m=s("bib_manual")
    if has(b) or has(m){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:body-size,leading:lead,entry-spacing:lead,hanging-indent:18pt)}else{m}
    }
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let children=a.fields().at("children",default:(a,))
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)])
    show heading.where(level:1): h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    a;parbreak()
  }
  let contact()=if named{
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])
    }
    if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
    for a in authors.filter(a=>has(a.at("email",default:"")) and not a.at("corresponding",default:false)){block(width:100%,[#a.name: #a.email])}
    if has(g("correspondence_phone")){block(width:100%,[Telephone: #g("correspondence_phone")])}
    if has(g("correspondence_fax")){block(width:100%,[Fax: #g("correspondence_fax")])}
  }

  let title(show-names:false)= {
    if has(meta.title){block(width:100%,strong(article));block(width:100%,above:6pt,below:12pt,strong(meta.title))}
    if has(g("running_title")){block(width:100%,[Running title: #g("running_title")])}
    if show-names and named{
      if authors.len()>0{
        block(width:100%,names)
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
        for a in authors.filter(a=>has(a.at("orcid",default:""))){block(width:100%,[#a.name: #a.orcid])}
      }
      contact()
    }
    for (k,label) in (("title_character_count","Title characters"),("body_word_count","Manuscript words"),("table_count","Tables"),("figure_count","Figures")){if has(g(k)){block(width:100%,[#label: #g(k)])}}
  }
  let private-end()=if named{
    section("acknowledgements","Acknowledgments")
    section("funding","Funding")
    section("author-contributions","Author contributions")
    section("competing-interests","Conflicts of interest")
    section("ethics-statement","Ethics statement")
  }
  let separate-figure(f)=context block(width:100%,above:6pt,below:6pt,align(left,[
    #f.supplement #if f.numbering!=none{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}. #if f.caption!=none{f.caption.body}
    #parbreak()
    Upload the original artwork separately. Use the Figures section and Separate figures export for a review copy of the image.
  ]))
  let full-appendix()=if has(s("appendix")){
    context{
      let image-count=counter(figure.where(kind:image)).get()
      let table-count=counter(figure.where(kind:table)).get()
      let equation-count=counter(math.equation).get()
      appendix()
      counter(figure.where(kind:image)).update(image-count)
      counter(figure.where(kind:table)).update(table-count)
      counter(math.equation).update(equation-count)
    }
  }
  if mode=="title"{title(show-names:false);}
  if mode=="author-info"{set page(numbering:none);title(show-names:true);private-end()}
  if mode in ("complete","main"){
    if named and (authors.len()>0 or ("acknowledgements","funding","author-contributions","competing-interests","ethics-statement").any(k=>has(s(k)))){{set page(numbering:none);title(show-names:true);private-end();pagebreak(weak:true)};counter(page).update(1)};title()
    if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
    if has(s("abstract")){
      if type-name=="letter" and mode=="main"{block(width:100%,[Letters do not require an abstract. Select Complete review copy to inspect the supplied abstract.])}
      else{section("abstract","Abstract")}
    }
    if terms.len()>0{
      if type-name=="letter" and mode=="main"{block(width:100%,[Letters do not require keywords. Select Complete review copy to inspect them.])}
      else{block(width:100%,[#strong[Keywords: ] #terms.join(", ")])}
    }
    if has(s("body")){
      pagebreak(weak:true)
      show heading:h=>if type-name=="letter"{block(width:100%,h.body)}else{h}
      show figure.where(kind:image):f=>if mode=="main"{separate-figure(f)}else{f}
      show figure.where(kind:table):f=>if mode=="main"{pagebreak(weak:true);f;pagebreak(weak:true)}else{f}
      s("body");parbreak()
    }
    
    section("consent","Consent")
    section("data-availability","Data availability")
    full-appendix()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib()}
    
    if has(s("tables")){
      if mode=="complete" or true{pagebreak(weak:true);show figure.where(kind:table): f=>{pagebreak(weak:true);f};s("tables")}
      else{block(width:100%,oni-export-notice("Tables: Submit this separately. Select “Separate tables” under Export file to create it.", "表格需另交。请在“导出文件”中选择“独立表格”生成文件。", "表格須另行提交。請在「匯出檔案」中選擇「獨立表格」產生檔案。"))}
    }
    if has(s("figure-legends")){
      if mode=="complete" or true{pagebreak(weak:true);section("figure-legends","Figure legends")}
      else{block(width:100%,oni-export-notice("Figure legends: Submit this separately. Select “Figure legends” under Export file to create it.", "图注需另交。请在“导出文件”中选择“独立图注”生成文件。", "圖說須另行提交。請在「匯出檔案」中選擇「獨立圖注」產生檔案。"))}
    }
    if has(s("figures")){
      pagebreak(weak:true)
      if mode=="complete"{section("figures","Figures")}
      else{
        show figure.where(kind:image): f=>separate-figure(f);section("figures","Figure legends for separate artwork")
      }
    }
    if has(s("supporting-information")){
      if mode=="complete"{section("supporting-information","Supplementary material")}
      else{block(width:100%,oni-export-notice("Supporting information: Submit this separately. Select “Supplementary material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。"))}
    }
    if has(s("graphical-abstract")){if mode=="complete"{heading(numbering:none)[Graphical abstract];{show figure:f=>f.body;s("graphical-abstract")}}else{oni-export-notice("Graphical abstract: Submit this separately. Select “Graphical abstract” under Export file to create it.", "图文摘要需另交。请在“导出文件”中选择“图形摘要”生成文件。", "圖文摘要須另行提交。請在「匯出檔案」中選擇「圖形摘要」產生檔案。")}}
    if named and has(s("cover-letter")){
      if mode=="complete"{section("cover-letter","Cover letter")}
      else{oni-export-notice("Cover letter: Submit this separately. Select “Cover letter” under Export file to create it.", "投稿信需另交。请在“导出文件”中选择“投稿信”生成文件。", "投稿信須另行提交。請在「匯出檔案」中選擇「投稿信」產生檔案。")}
    }
  }
  if mode=="figures"{set page(numbering:none,header:none);show figure:f=>{pagebreak(weak:true);f.body};s("figures")}
  if mode=="tables"{if has(s("tables")){show figure.where(kind:table):f=>{pagebreak(weak:true);f};s("tables");bib()}}
  if mode=="legends"{if has(s("figure-legends")){section("figure-legends","Figure legends");bib()}}
  if mode=="supplement"{if has(meta.title){block(width:100%,strong(meta.title))};section("supporting-information","Supplementary material");if has(s("supporting-information")){bib()}}
  if mode=="cover" and named{if has(s("cover-letter")){block(width:100%,strong(article));section("cover-letter","Cover letter");section("ethics-statement","Ethics statement");section("competing-interests","Conflicts of interest");contact();bib()}}
  if mode=="graphical"{set page(width:160mm,height:90mm,margin:0pt,numbering:none);show figure:f=>f.body;s("graphical-abstract")}
}
