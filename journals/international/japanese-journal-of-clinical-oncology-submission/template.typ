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
  let type-name=g("article_type",d:"original")
  let article=("original":"Original Article","review":"Review Article","case":"Case Report","trial-note":"Clinical Trial Note","genetics":"Cancer Genetics Report","epidemiology":"Epidemiology Note","technical":"Technical Note","short":"Short Communication","letter":"Letter to the Editor","image":"Image of the Month").at(type-name,default:"Original Article")
  let named=not meta.is_blind and mode in ("complete","main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}])
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  set page(paper:g("paper_size",d:"a4"),margin:25mm,header:context {align(right)[#counter(page).display("1")]})
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading: 15.6pt,spacing: 15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading: 15.6pt,spacing: 15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading: 15.6pt,spacing: 15.6pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  let item(k,label,fs:12pt)=if has(g(k)){block(width:100%,text(size:fs,[#strong(label) #g(k)]))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let part-label(label)=block(width:100%,sticky:true,above:6pt,below:6pt,strong(label))
  let appendix()={
    if has(s("appendix")){
      let c=s("appendix")
      let children=c.fields().at("children",default:(c,))
      if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      c;parbreak()
    }
  }
  let bib()={
    let b=s("bibliography")
    let manual=s("bib_manual")
    if has(b) or has(manual){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:12pt,leading: 15.6pt,entry-spacing: 15.6pt,hanging-indent:18pt)}else{manual}
    }
  }
  let title-sheet()={
    if has(meta.title) or authors.len()>0{
      block(width:100%,strong(article))
      if has(meta.title){block(width:100%,sticky:authors.len()>0,strong(meta.title))}
      if authors.len()>0 and type-name!="image"{
        block(width:100%,names.join([, ]))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        for a in contacts{block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        item("correspondence_address",[Address:])
        item("correspondence_phone",[Telephone:])
        item("correspondence_fax",[Fax:])
      }
      item("running_title",[Running head:])
    }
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
        align(center,r.body)
        caption
        alt-line(meaningful-alt(r.body,r.title))
      }else{caption}
      if kind==image and not artwork{alt-line(meaningful-alt(r.body,r.title))}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  if mode in ("complete","main"){
    title-sheet()
    let main-content=has(s("abstract")) or has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix"))
    if main-content and type-name!="image" and (has(meta.title) or authors.len()>0){pagebreak(weak:true)}
    let requires-abstract=type-name not in ("image","letter")
    if has(s("abstract")){
      if requires-abstract or mode=="complete"{section("abstract","Abstract")}
      else{part-label([An abstract is not required for this category. Review the complete copy or move relevant text into the manuscript.])}
    }
    if has(s("mini-abstract")){
      if type-name!="image" or mode=="complete"{section("mini-abstract","Mini-abstract")}
      else{part-label([A mini-abstract is not required for this category. Review the complete copy or move relevant text into the manuscript.])}
    }
    let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
    if terms.len()>0{
      if requires-abstract or mode=="complete"{block(width:100%,[#strong[Key words:] #terms.join(", ")])}
      else{part-label([Keywords are not required for this category. Review the complete copy or move relevant terms into the manuscript.])}
    }
    if has(s("graphical-abstract")){
      if mode=="complete"{
        heading(numbering:none)[Graphical abstract]
        show figure.where(kind:image):set figure(numbering:none)
        show figure.where(kind:image):it=>{
          let parts=oni-parts(it)
          if parts==none{it}else{parts.body;if parts.title!=none{block(width:100%,parts.title)}}
        }
        s("graphical-abstract")
        parbreak()
      }
      else{part-label(oni-export-notice("Graphical abstract: Submit this separately. Select “Graphical abstract” under Export file to create it.", "图文摘要需另交。请在“导出文件”中选择“图文摘要”生成文件。", "圖文摘要須另行提交。請在「匯出檔案」中選擇「圖文摘要」產生檔案。"))}
    }
    if has(s("body")){
      if type-name=="image" and mode=="complete"{s("body")}
      else if mode=="main"{capture(s("body"),tables:true)}
      else{capture(s("body"),tables:true,images:false)}
      parbreak()
    }
    if named and type-name=="image" and authors.len()>0{
      for a in authors{block(width:100%,[#a.name#if units(a).len()>0{[, #units(a).join("; ")]}])}
      for a in contacts{block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
      item("correspondence_address",[Address:])
      item("correspondence_phone",[Telephone:])
      item("correspondence_fax",[Fax:])
    }
    if named{
      for (k,label) in (("author-contributions","Author contributions"),("acknowledgements","Acknowledgements"),("funding","Funding"),("competing-interests","Conflict of interest statement"),("declaration","Declaration"),("ethics-statement","Ethics approval")){section(k,label)}
    }
    section("consent","Consent for publication")
    section("data-availability","Data availability")
    if has(s("appendix")){if mode=="complete"{appendix()}else{part-label(oni-export-notice("Appendix material: Submit this separately. Select “Supplementary material” under Export file to create it.", "附录需另交。请在“导出文件”中选择“补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「補充材料」產生檔案。"))}}
    bib()
    capture(s("tables"),tables:true,images:mode=="main")
    capture(s("figures"),tables:true,images:mode=="main")
    deferred(table)
    if mode=="main"{deferred(image)}
    if has(s("figure-legends")){pagebreak(weak:true);section("figure-legends","Figure legends")}
    if has(s("supporting-information")){if mode=="complete"{section("supporting-information","Supplementary material")}else{part-label(oni-export-notice("Supplementary material: Submit this separately. Select “Supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“补充材料”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「補充材料」產生檔案。"))}}
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    section("supporting-information","Supplementary material")
    appendix()
    bib()
  }
  if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    capture({s("body");s("tables");s("figures")},source-only:true)
    deferred(image,artwork:true)
    section("figure-legends","Figure legends")
  }
  if mode=="graphical"{
    show figure.where(kind:image):set figure(numbering:none)
    show figure.where(kind:image):it=>{
      let parts=oni-parts(it)
      if parts==none{it}else{parts.body}
    }
    if has(s("graphical-abstract")){s("graphical-abstract")}
  }
}
