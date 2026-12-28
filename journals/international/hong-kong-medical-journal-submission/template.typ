#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind { (("data-availability", meta.at("anonymous_data_availability", default: "")),).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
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
  let article=("original": "Original Article", "review": "Review Article", "case": "Case Report", "letter": "Letter to the Editor", "medical-practice": "Medical Practice", "perspective": "Perspective", "pictorial": "Pictorial Medicine", "commentary": "Commentary", "editorial": "Editorial").at(type-name,default:"Original Article")
  let named=not meta.is_blind and mode in ("complete","title","main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}])
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show raw: set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):q=>block(inset:(x:2em),q.body)
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set table(stroke:none,inset:(x:4pt,y:4pt),align:left+top)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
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
      if has(b){render-bib(b,size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:18pt)}else{manual}
    }
  }
  let title-sheet()={
    if has(meta.title) or authors.len()>0{
      block(width:100%,text(weight:"bold",[HONG KONG MEDICAL JOURNAL]))
      block(width:100%,text(weight:"bold",upper(article)))
      if named and has(g("running_author")){align(right,text(size:10pt,[Running title (left): #g("running_author")]))}
      if has(g("running_title")){align(right,text(size:10pt,[Running title (right): #g("running_title")]))}
      v(12pt)
      if has(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title))}
      if authors.len()>0{
        block(width:100%,names.join([, ]))
        if has(g("qualifications")){item("qualifications",[Qualifications:],fs:10pt)}
        for (i,u) in orgs.enumerate(){block(width:100%,text(size:10pt,[#super(str(i+1)) #u]))}
        if contacts.len()>0{
          for a in contacts{block(width:100%,text(size:10pt,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}]))}
        }
        item("correspondence_address",[Address:],fs:10pt)
        item("correspondence_phone",[Telephone:],fs:10pt)
      }
      if named{
        for (k,label) in (("author-contributions","Author contributions"),("competing-interests","Conflicts of interest"),("acknowledgements","Acknowledgements"),("declaration","Declaration"),("funding","Funding/support"),("ethics-statement","Ethics approval"),("consent","Patient consent")){
          if has(s(k)){part-label(label);s(k);parbreak()}
        }
      }
    }
  }
  if mode=="title"{title-sheet()}
  if mode in ("complete","main"){
    if named and (has(meta.title) or authors.len()>0){title-sheet();pagebreak(weak:true)}
    if has(meta.title){block(width:100%,strong[HONG KONG MEDICAL JOURNAL]);block(width:100%,strong(upper(article)));v(12pt);block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
    let requires-abstract=type-name not in ("case","letter","perspective","pictorial","commentary","editorial")
    if has(s("abstract")){
      if requires-abstract or mode=="complete"{
        heading(numbering:none)[Abstract]
        s("abstract");parbreak()
      }else{block(width:100%,[An abstract is not required for this manuscript category. Review the complete copy or move relevant text to the main text.])}
    }
    let summary-panel(k,label)=if has(g(k)){
      block(width:100%,above:8pt,below:4pt,{
        block(width:100%,fill:rgb("#808080"),inset:(x:5.4pt,y:4pt),sticky:true,strong(label))
        block(width:100%,fill:rgb("#e0e0e0"),inset:(x:5.4pt,y:5pt),stroke:(bottom:.5pt),{
          set text(size:11pt)
          set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
          for point in g(k).split("\n").filter(has){[• #point];parbreak()}
        })
      })
    }
    summary-panel("new_knowledge",[New knowledge added by this study])
    summary-panel("clinical_implications",[Implications for clinical practice or policy])
    let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
    if terms.len()>0{block(width:100%,[#strong[Key words:] #terms.join("; ")])}
    if has(s("body")){s("body");parbreak()}
    if has(s("data-availability")){section("data-availability","Data availability")}
    appendix()
    bib()
    if has(s("tables")){pagebreak(weak:true);section("tables","Tables")}
    if has(s("figure-legends")){pagebreak(weak:true);section("figure-legends","Figure legends")}
    if has(s("figures")){pagebreak(weak:true);section("figures","Figures")}
    if has(s("supporting-information")){
      if mode=="complete"{pagebreak(weak:true);section("supporting-information","Supplementary material")}
      else{part-label(oni-export-notice("Supplementary material: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。"))}
    }
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    section("supporting-information","Supplementary material")
    bib()
  }
}
