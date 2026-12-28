#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {
    let result = slots
    for (original, safe) in (("consent", "consent-blind"), ("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named = not meta.is_blind and mode in ("complete", "title", "main", "cover",)
  let type-name=g("article_type",d:"regular")
  let article=("regular":"Original Article","review":"Review","case":"Case Report","technical":"Technical Procedure","letter":"Letter to the Editor").at(type-name,default:"Original Article")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:(top:40mm,bottom:30mm,left:30mm,right:30mm),numbering:"1",number-align:center+bottom)
  set page(header:if has(g("running_title")){align(right,text(size:10pt,g("running_title")))}else{none})
  let body-size=10pt
  let lead=body-size*1.3
  set text(font:("Times New Roman",)+latin-serif,size:body-size,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:body-size)
  show heading:set block(width:100%,sticky:true,above:lead+2.4pt,below:lead)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:body-size,style:"italic")
  set math.equation(numbering:"(1)",supplement:[Eq.])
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
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:5pt,y:lead/2))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry: set text(size:body-size)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(separator:none) if mode in ("figures","tables","legends")
  show footnote.entry: f=>context{
    if not query(<journal-table-note>).any(item=>item.value.loc==f.note.location()) and not query(<export-hidden-note>).any(item=>item.value==f.note.location()){f}
  }
  let table-body(body,after:none,note:none)={
      counter("journal-table-note").update(0)
      context {
        let start=here()
        {
          show footnote: f=>{
            counter("journal-table-note").step()
            context {
              let note-index=counter("journal-table-note").get().first() - 1
              let symbols=("*","†","‡","§","¶")
              let mark=symbols.at(calc.rem(note-index,symbols.len()))*(calc.floor(note-index/symbols.len())+1)
              [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body)) <journal-table-note>]
            }
          }
          body
        }
        after
        if note!=none{
          set text(size:body-size)
          set par(leading:lead,spacing:lead)
          block(width:100%,above:4pt,align(left,note))
        }
        context {
          for item in query(selector(<journal-table-note>).after(start).before(here())){
            set text(size:body-size)
            set par(leading:lead,spacing:lead)
            block(width:100%,above:4pt,align(left,[#super(item.value.mark) #item.value.body]))
          }
        }
      }
  }
  show: oni-figures.with(layout: parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(6pt,weak:true)}
      table-body(parts.body,after:if not parts.above{v(6pt,weak:true)+parts.captions},note:parts.note)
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
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        for a in authors.filter(a=>has(a.at("orcid",default:""))){block(width:100%,[#a.name: #a.orcid])}
      }
      contact()
    }
  }
  let private-end()=if named{
    section("acknowledgements","Acknowledgments")
    section("funding","Funding")
    section("author-contributions","Author contributions")
    section("competing-interests","Conflicts of interest")
    section("ethics-statement","Ethics statement")
  }
  let capture-art(content, source-only:false, markers:true) = {
    show figure.where(kind:image):set figure(alt:"Figure is collected for its designated output.")
    show figure.where(kind:table):set figure(alt:"Table is collected for its designated output.")
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<submission-collected>])
      if markers and not source-only{
        block(width:100%,above:6pt,below:6pt)[
          #if f.kind==image and mode=="main"{
            [#f.supplement #n: #oni-export-notice("See Separate figures and Figure legends exports.", "见独立图件及图注导出。", "見獨立圖件及圖說匯出。")]
          }else if mode=="main"{[#f.supplement #n: #oni-export-notice("See Separate tables export.", "见独立表格导出。", "見獨立表格匯出。")]}else{[Insert #f.supplement #n here.]}
        ]
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<submission-collected>#if markers and not source-only{block(width:100%,above:6pt,below:6pt,[Unnumbered table is included in Separate tables export.])}])
    }
    if source-only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k, legends:false, picture-only:false)=context {
    let items=query(<submission-collected>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{if mode!="legends"{pagebreak(weak:true)};heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
        let caption=if x.n!=none or x.title!=none{[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
        if not legends and (i>0 or mode not in ("figures","tables","legends")){pagebreak(weak:true)}
        if k==table{
          if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
          table-body(x.body,note:x.note)
        }else{
          if not legends{align(center,x.body)}
          if not picture-only and caption!=none{block(width:100%,above:6pt,caption)}
        }
        if not picture-only and x.translated!=none{block(x.translated)}
        if not picture-only and k!=table{if x.note!=none{block(x.note)};x.footnotes}
      }
  }
  let full-appendix()=if has(s("appendix")){
    context{
      let saved=(counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
      capture-art(appendix())
      for (c,n) in saved{c.update(n)}
    }
  }
  if mode=="title"{title(show-names:true);if named{section("funding","Funding")}}
  if mode in ("complete","main"){
    title(show-names:true)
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
      show heading:h=>if type-name=="letter"{block(width:100%,h.body)}else{h}
      capture-art(s("body"))
      parbreak()
    }
    section("consent","Consent")
    full-appendix()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib()}
    private-end();section("data-availability","Data availability")
    if has(s("tables")){capture-art(s("tables"),markers:mode=="main")}
    if has(s("figures")){capture-art(s("figures"),markers:mode=="main")}
    if mode=="complete"{
      deferred(table)
      section("figure-legends","Figure legends")
      deferred(image)
    }else if has(s("figure-legends")){block(width:100%,oni-export-notice("See Figure legends export.","见独立图注导出。","見獨立圖說匯出。"))}
    if has(s("supporting-information")){
      if mode=="complete"{section("supporting-information","Supplementary material")}
      else{block(width:100%,oni-export-notice("Supporting information: Submit this separately. Select “Supplementary material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。"))}
    }
    if named and has(s("cover-letter")){
      if mode=="complete"{section("cover-letter","Cover letter")}
      else{oni-export-notice("Cover letter: Submit this separately. Select “Cover letter” under Export file to create it.", "投稿信需另交。请在“导出文件”中选择“投稿信”生成文件。", "投稿信須另行提交。請在「匯出檔案」中選擇「投稿信」產生檔案。")}
    }
  }
  if mode in ("figures","tables","legends"){
    if mode=="figures"{set page(numbering:none,header:none)}
    capture-art(s("body"),source-only:true)
    if has(s("appendix")){capture-art(appendix(),source-only:true)}
    capture-art(s(if mode=="tables"{"tables"}else{"figures"}),source-only:true)
    if mode=="tables"{deferred(table)}
    else if mode=="legends"{deferred(image,legends:true);s("figure-legends")}
    else{deferred(image,picture-only:true)}
  }
  if mode=="supplement"{if has(meta.title){block(width:100%,strong(meta.title))};section("supporting-information","Supplementary material");if has(s("supporting-information")){bib()}}
  if mode=="cover" and named{section("cover-letter","Cover letter");if has(s("cover-letter")){bib()}}
}
