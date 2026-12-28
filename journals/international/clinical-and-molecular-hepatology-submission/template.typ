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
  let named=not meta.is_blind and mode in ("complete","main","title")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>numbering("1",orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])
  let type-name=g("article_type",d:"original")
  let article=("original":"Original Article","review":"Review","editorial":"Editorial","letter":"Letter to the Editor","snapshot":"Snapshot","special":"Special Topic","correspondence":"Correspondence").at(type-name,default:"Original Article")
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:13pt,spacing:13pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:16pt,below:10pt)
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:10pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  // Captioned tables keep notes beneath their own table; do not repeat them in the page footnote area.
  show footnote.entry: f=>context{
    if not query(<local-table-note>).any(item=>item.value.loc==f.note.location()){f}
  }
  show: oni-figures.with(layout: parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(8pt,weak:true)}
      counter("local-table-notes").update(0)
      context {
        let start=here()
        {
          show footnote: f=>{
            counter("local-table-notes").step()
            context {
              let n=counter("local-table-notes").get().first()
              let mark=("*","†","‡","§","||","**","††","‡‡","§§").at(n - 1,default:str(n))
              [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body)) <local-table-note>]
            }
          }
          parts.body
        }
        if not parts.above{v(8pt,weak:true);parts.captions}
        if parts.note!=none{block(width:100%,above:4pt,align(left,parts.note))}
        context {
          for item in query(selector(<local-table-note>).after(start).before(here())){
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
      if has(b){render-bib(b,size:10pt,leading:13pt,entry-spacing:13pt,hanging-indent:18pt)}else{m}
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
    if has(meta.title){block(width:100%,strong(article));block(width:100%,above:6pt,below:12pt,strong(meta.title))}
    if has(g("running_title")){block(width:100%,[#strong[Running title:] #g("running_title")])}
    if authors.len()>0{
      block(width:100%,names)
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("1",i+1)) #u])}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])
      }
      for a in authors.filter(a=>has(a.at("orcid",default:""))){block(width:100%,[#a.name: ORCID #a.orcid])}
      if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      if has(g("correspondence_phone")){block(width:100%,[Telephone: #g("correspondence_phone")])}
      if has(g("correspondence_fax")){block(width:100%,[Fax: #g("correspondence_fax")])}
    }
  }
  let disclosures()=if named{
    for (k,label) in (("author-contributions","Author contributions"),("declaration","Declaration"),("funding","Funding"),("acknowledgements","Acknowledgments"),("competing-interests","Conflict of interest statement")){section(k,label)}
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
      if (kind==table and not artwork) or (artwork and i>0){pagebreak(weak:true)}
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
  if mode=="title"{title();section("abbreviations","Abbreviations")}
  if mode in ("complete","main"){
    if named{
      title()
      section("abbreviations","Abbreviations")
      if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
    }
    if not named and has(meta.title){block(width:100%,strong(meta.title))}
    let needs-abstract=type-name in ("original","review")
    if has(s("abstract")){
      if needs-abstract or mode=="complete"{section("abstract","Abstract")}
      else{block(width:100%,[This article category does not require an abstract. Review the complete copy or incorporate relevant text into the body.])}
    }
    
    if terms.len()>0{
      if needs-abstract or mode=="complete"{block(width:100%,[#strong[Keywords:] #terms.join("; ")])}
      else{block(width:100%,[This category does not require keywords. Review the complete copy or incorporate relevant terms into the text.])}
    }
    if has(s("highlights")){
      block(width:100%,stroke:.6pt,inset:8pt,above:8pt,below:12pt,[#strong[Highlights]#parbreak()#s("highlights")])
    }
    if has(s("graphical-abstract")){
      if mode=="complete"{
        heading(numbering:none)[Graphical abstract]
        {show figure.where(kind:image):f=>f.body;s("graphical-abstract")}
        counter(figure.where(kind:image)).update(0)
        parbreak()
      }else{block(width:100%,oni-export-notice("Graphical abstract: Submit this separately. Select “Graphical abstract” under Export file to create it.", "图文摘要需另交。请在“导出文件”中选择“图形摘要”生成文件。", "圖文摘要須另行提交。請在「匯出檔案」中選擇「圖形摘要」產生檔案。"))}
    }
    if has(s("body")){
      if mode=="main"{capture(s("body"),tables:true)}else{capture(s("body"),tables:true,images:false)}
      parbreak()
    }
    section("ethics-statement","Ethics statement")
    section("consent","Consent")
    section("data-availability","Data availability")
    section("ai-declaration","AI disclosure")
    disclosures()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib()}
    capture(s("tables"),tables:true,images:mode=="main")
    if mode=="main"{capture(s("figures"),tables:true)}else{capture(s("figures"),tables:true,images:false)}
    deferred(table)
    if mode=="main"{deferred(image)}
    if has(s("figure-legends")){pagebreak(weak:true);section("figure-legends","Figure legends")}
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    if has(s("supporting-information")){
      if mode=="complete"{pagebreak(weak:true);section("supporting-information","Supplementary material")}
      else{block(width:100%,oni-export-notice("Supplementary material: Submit this separately. Select “Supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。"))}
    }
  }
  if mode in ("figures","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture({s("body");s("tables");s("figures")},source-only:true,tables:mode=="tables",images:mode=="figures")
    deferred(if mode=="tables"{table}else{image},artwork:true)
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,strong(meta.title))}
    section("supporting-information","Supplementary material")
    if has(s("supporting-information")){bib()}
  }
  if mode=="graphical"{
    set page(numbering:none)
    if has(s("graphical-abstract")){show figure.where(kind:image): f=>f.body;s("graphical-abstract")}
  }
  
}
