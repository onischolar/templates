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
  let named=not meta.is_blind and mode in ("complete","title","main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])
  let type-name=g("article_type",d:"original")
  let article=("original":"Original Article","review":"Review Article","case":"Case Report","letter":"Letter to the Editor","technical":"Technical Note","video":"Video Vignette").at(type-name,default:"Original Article")
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:12pt,spacing:12pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:16pt,below:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:11pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
  // No automatic body footnotes; keep their actual text at the reference point.
  show footnote: f=>[ (#f.body)]
  show footnote.entry: _=>[]
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  // Captioned tables may have notes; keep them beneath the table.
  show: oni-figures.with(layout: parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(8pt,weak:true)}
      counter("ajs-table-notes").update(0)
      context {
        let start=here()
        {
          show footnote: f=>{
            counter("ajs-table-notes").step()
            context {
              let mark=numbering("a",counter("ajs-table-notes").get().first())
              [#super(mark)#metadata((mark:mark,body:f.body)) <ajs-note>]
            }
          }
          parts.body
        }
        if not parts.above{v(8pt,weak:true);parts.captions}
        if parts.note!=none{block(width:100%,above:4pt,align(left,parts.note))}
        context {
          for item in query(selector(<ajs-note>).after(start).before(here())){
            block(width:100%,above:4pt,align(left,[#super(item.value.mark) #item.value.body]))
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
  let title()={
    if has(meta.title){block(width:100%,strong(article))}
    if has(meta.title){block(width:100%,above:6pt,below:12pt,text(size:18pt,weight:"bold",meta.title))}
    if authors.len()>0{
      block(width:100%,names)
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      if has(g("correspondence_phone")){block(width:100%,[Telephone: #g("correspondence_phone")])}
      if has(g("correspondence_fax")){block(width:100%,[Fax: #g("correspondence_fax")])}
    }
  }
  let private-title()=if named{
    for (k,label) in (("acknowledgements","Acknowledgments"),("funding","Funding"),("competing-interests","Declaration of competing interests"),("author-contributions","Author contributions"),("ethics-statement","Ethics statement"),("declaration","Declaration")){section(k,label)}
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[Insert Table #n here.])}
          else{block(width:100%,above:6pt,below:6pt,[Insert Figure #n here — select Separate figures to export the image.])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(above:6pt,below:6pt)[Insert unnumbered table here.]}
      ])
      if source-only{
        show selector(text).or(raw).or(quote):none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if rows.len()>0 and not artwork and kind==image{pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,r) in rows.enumerate(){
      if kind==table or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;r.body}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{[Figure #r.n]})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  if mode=="title"{title();private-title()}
  if mode in ("complete","main"){
    if named{title();private-title();if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}}
    if has(meta.title) and (not named or has(s("body")) or has(s("abstract"))){block(width:100%,text(size:16pt,weight:"bold",meta.title))}
    let needs-abstract=type-name not in ("letter","video")
    if has(s("abstract")){
      if needs-abstract or mode=="complete"{section("abstract","Abstract")}
      else{block(width:100%,[This article category does not require an abstract. Review the complete copy or incorporate relevant text into the body.])}
    }
    if has(g("trial_registration")){block(width:100%,[#strong[Trial registration:] #g("trial_registration")])}
    if terms.len()>0{
      if needs-abstract or mode=="complete"{block(width:100%,[#strong[Keywords:] #terms.join(", ")])}
      else{block(width:100%,[This category does not require keywords. Review the complete copy or incorporate relevant terms into the text.])}
    }
    if has(s("body")){
      counter(heading).update(0)
      show heading.where(level:1): h=>context {
        if has(s("abstract")) or terms.len()>0 or has(g("trial_registration")) or counter(heading).at(h.location()).first() > 1 {pagebreak(weak:true)}
        h
      }
      if mode=="main"{capture(s("body"))}else{s("body")}
      parbreak()
    }
    section("consent","Consent")
    section("data-availability","Data availability")
    section("ai-declaration","Declaration of generative AI and AI-assisted technologies in the writing process")
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib()}
    if has(s("tables")){pagebreak(weak:true);section("tables","Tables")}
    if has(s("figure-legends")){pagebreak(weak:true);section("figure-legends","Figure legends")}
    if has(s("figures")){
      if mode=="complete"{section("figures","Figures")}else{capture(s("figures"))}
    }
    if has(s("appendix")){
      pagebreak(weak:true)
      if mode=="main"{capture(appendix())}else{appendix()}
    }
    if mode=="main"{deferred(image)}
    if has(s("supporting-information")){
      if mode=="complete"{pagebreak(weak:true);section("supporting-information","Supplementary material")}
      else{block(width:100%,oni-export-notice("Supplementary material: Submit this separately. Select “Supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。"))}
    }
  }
  if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    capture({s("body");s("tables");s("figures");appendix()},source-only:true)
    deferred(image,artwork:true)
    section("figure-legends","Figure legends")
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    section("supporting-information","Supplementary material")
    if has(s("supporting-information")){bib()}
  }
}
