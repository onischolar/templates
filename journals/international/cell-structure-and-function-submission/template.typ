#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  let s(k)=slots.at(if (meta.is_blind) and k in ("consent", "data-availability",) {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"complete")
  let named=not meta.is_blind and mode in ("complete","main","title","cover")
  let type-name=g("article_type",d:"regular")
  let article=("regular":"Research Article","review":"Review","mini-review":"Mini-review","note":"Technical Note","perspective":"Perspective").at(type-name,default:"Research Article")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:12pt,spacing:12pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,sticky:true,above:16pt,below:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:12pt,style:"italic")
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
  show figure.caption.where(position:top):c=>upper(c)
  show figure.caption:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show footnote: f=>if mode in ("complete","main"){
    counter("article-body-note").step()
    context{
      let mark=counter("article-body-note").get().first()
      [#super(str(mark))#metadata((mark:mark,body:f.body)) <article-body-note>]
    }
  }else{f}
  show footnote.entry: f=>context{
    if mode not in ("complete","main") and not query(<journal-table-note>).any(item=>item.value.loc==f.note.location()) and not query(<export-hidden-note>).any(item=>item.value==f.note.location()){f}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if mode in ("complete","main","figures","tables","legends")
  let table-body(body,after:none,note:none)={
      counter("journal-table-note").update(0)
      context {
        let start=here()
        {
          show footnote: f=>{
            counter("journal-table-note").step()
            context {
              let mark=numbering("a",counter("journal-table-note").get().first())+")"
              [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body)) <journal-table-note>]
            }
          }
          body
        }
        after
        if note!=none{block(width:100%,above:4pt,align(left,note))}
        context {
          for item in query(selector(<journal-table-note>).after(start).before(here())){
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
      if has(b){render-bib(b,size:12pt,leading:12pt,entry-spacing:12pt,hanging-indent:18pt)}else{m}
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
  }
  let title()={
    if has(meta.title){block(width:100%,above:6pt,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if has(meta.title){block(width:100%,text(size:10pt,article))}
    if authors.len()>0{
      block(width:100%,names)
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    }
    if terms.len()>0{block(width:100%,[#strong[Keywords:] #terms.join(", ")])}
    if named and has(g("running_title")){block(width:100%,[#strong[Running title:] #g("running_title")])}
    contact()
  }
  let capture-art(content, source-only:false, markers:true) = {
    show figure.where(kind:image):set figure(alt:"Figure is collected for its designated output.")
    show figure.where(kind:table):set figure(alt:"Table is collected for its designated output.")
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<submission-collected>])
      if markers and not source-only{block(width:100%,above:6pt,below:6pt,[Insert #f.supplement #n here.])}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<submission-collected>#if markers and not source-only{block(width:100%,above:6pt,below:6pt,[Insert unnumbered table here.])}])
    }
    if source-only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k, legends:false, picture-only:false)=context {
    let items=query(<submission-collected>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
        let caption=if x.n!=none or x.title!=none{[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
        if not legends and (i>0 or mode not in ("figures","tables")){pagebreak(weak:true)}
        if k==table{
          if caption!=none{block(width:100%,below:6pt,sticky:true,upper(caption))}
          table-body(x.body,note:x.note)
        }else{
          if not legends{align(center,x.body)}
          if not picture-only and caption!=none{block(width:100%,above:6pt,caption)}
          else if picture-only and x.n!=none{block(width:100%,above:6pt,[#x.supplement #x.n])}
        }
        if not picture-only{
          if x.translated!=none{block(x.translated)}
          if k!=table{if x.note!=none{block(x.note)};x.footnotes}
        }
      }
  }
  let private-end()=if named{
    section("acknowledgements","Acknowledgments")
    section("funding","Funding")
    section("author-contributions","Author Contribution Statement")
    section("competing-interests","Conflict of Interest Statement")
  }
  if mode=="title"{title()}
  if mode in ("complete","main"){
    title()
    if not named and has(meta.title){block(width:100%,strong(meta.title))}
    if has(s("body")) or has(s("abstract")){if has(meta.title){pagebreak(weak:true)}}
    context{
      let notes=query(<article-body-note>)
      if notes.len()>0 or has(s("abbreviations")) or (named and has(g("present_address"))){
        if named and has(g("present_address")){block(width:100%,[#super("*") #g("present_address")])}
        if notes.len()>0{
          heading(numbering:none)[Footnotes]
          for n in notes{block(width:100%,[#super(str(n.value.mark)) #n.value.body])}
        }
        section("abbreviations","Abbreviations")
        pagebreak(weak:true)
      }
    }
    section("abstract","Abstract")
    if has(s("abstract")) and has(s("body")){pagebreak(weak:true)}
    if has(s("graphical-abstract")){
      if mode=="complete"{
        heading(numbering:none)[Graphical Abstract]
        {show figure:f=>f.body;show image:set image(width:50mm,height:50mm,fit:"contain");s("graphical-abstract")}
        counter(figure.where(kind:image)).update(0)
      }else{block(width:100%,oni-export-notice("Graphical abstract: Select “Graphical abstract” to export the separate file.","图形摘要：请选择“图形摘要”导出独立文件。","圖形摘要：請選擇「圖形摘要」匯出獨立檔案。"))}
    }
    capture-art(s("body"))
    parbreak()
    private-end()
    section("ethics-statement","Ethics statement")
    section("consent","Consent")
    section("data-availability","Data availability")
    bib()
    if has(s("appendix")){capture-art(appendix())}
    if has(s("tables")){capture-art(s("tables"),markers:false)}
    if has(s("figures")){capture-art(s("figures"),markers:false)}
    deferred(table)
    section("figure-legends","Figure legends")
    deferred(image,legends:true)
    deferred(image,picture-only:true)
    if has(s("supporting-information")){
      if mode=="complete"{section("supporting-information","Supplementary material")}
      else{block(width:100%,oni-export-notice("Supporting information: Submit this separately. Select “Supplementary material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。"))}
    }
    if named and has(s("cover-letter")){
        if mode=="complete"{section("cover-letter","Cover letter")}else{block(width:100%,oni-export-notice("Cover letter: Submit this separately. Select “Cover letter” under Export file to create it.", "投稿信需另交。请在“导出文件”中选择“投稿信”生成文件。", "投稿信須另行提交。請在「匯出檔案」中選擇「投稿信」產生檔案。"))}
      }
  }
  if mode=="figures"{
    set page(numbering:none)
    capture-art(s("body"),source-only:true)
    if has(s("appendix")){capture-art(appendix(),source-only:true)}
    capture-art(s("figures"),source-only:true)
    deferred(image)
  }
  if mode=="tables"{
    capture-art(s("body"),source-only:true)
    if has(s("appendix")){capture-art(appendix(),source-only:true)}
    capture-art(s("tables"),source-only:true)
    deferred(table)
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    section("supporting-information","Supplementary material")
    if has(s("supporting-information")){bib()}
  }
  if mode=="cover"{if named{section("cover-letter","Cover letter");if has(s("cover-letter")){bib()}}}
  if mode=="graphical"{
    set page(width:50mm,height:50mm,margin:0pt,numbering:none)
    show figure:f=>f.body
    show image:set image(width:50mm,height:50mm,fit:"contain")
    s("graphical-abstract")
  }
}
