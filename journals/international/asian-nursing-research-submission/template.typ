#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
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
  let article=("original":"Research Article","review":"Review Article","editorial":"Editorial","commentary":"Commentary","letter":"Letter to the Editor").at(type-name,default:"Research Article")
  let named = not meta.is_blind and mode in ("complete","title","main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}])
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:25mm,header:context {align(right)[#counter(page).display("1")]})
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:12pt,spacing:12pt,justify:false,first-line-indent:0pt)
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
  show figure.caption:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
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
      if has(b){render-bib(b,size:12pt,leading:12pt,entry-spacing:12pt,hanging-indent:18pt)}else{manual}
    }
  }
  let record-art(f)=context{
    let p=oni-parts(f)
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let body=if p!=none{p.body}else{f.body}
    let title=if p!=none{p.title}else if f.caption!=none{f.caption.body}else{none}
    let translated=if p!=none{p.translated}else{none}
    let note=if p!=none{p.note}else{none}
    let notes=if p!=none{p.footnotes}else{none}
    pdf.artifact([#metadata((kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:body,title:title,translated:translated,note:note,footnotes:notes))<anr-art>])
  }
  let anchor(kind,n)=label("anr-art-"+(if kind==table{"table"}else{"figure"})+"-"+str(n))
  show ref:r=>context{
    let f=r.element
    if f!=none and f.func()==figure and f.numbering!=none and query(<anr-art>).any(m=>m.value.origin==f.location()){
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      let tag=if r.supplement==auto{f.supplement}else{r.supplement}
      link(anchor(f.kind,n),[#if tag!=none{[#tag ]}#numbering(f.numbering,n)])
    }else{r}
  }
  let capture-art(body)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):record-art
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<anr-art>])
    body
  }
  let display-note=counter("anr-display-note")
  show footnote.entry:e=>context{
    if not query(<anr-display-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  let display-body(body)=context{
    set footnote.entry(separator:none)
    let origin=here()
    display-note.update(0)
    {
      show footnote:f=>context{
        display-note.step()
        context{
          let n=display-note.get().first()
          [#metadata((origin:origin,n:n,loc:f.location(),body:f.body))<anr-display-note>#super(numbering("a",n))]
          counter(footnote).update(n=>calc.max(0,n - 1))
        }
      }
      body
    }
    context{
      let entries=query(<anr-display-note>).map(m=>m.value).filter(v=>v.origin==origin)
      for n in entries{
        block(width:100%,above:4pt,[#super(numbering("a",n.n)) #n.body])
      }
    }
  }
  let render-art(kind)=context{
    for item in query(<anr-art>).map(m=>m.value).filter(v=>v.kind==kind){
      pagebreak(weak:true)
      if item.n!=none and item.numbering!=none{pdf.artifact([#metadata(none)#anchor(kind,item.n)])}
      let cap=if item.title!=none{
        block(width:100%,sticky:kind==table,above:6pt,below:6pt,[
          #if item.numbering!=none and item.n!=none{[#item.supplement #numbering(item.numbering,item.n). ]}#item.title
        ])
      }
      display-body({
        if kind==table{cap;item.body}else{align(center,item.body);cap}
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
        item.footnotes
      })
    }
  }
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  let title-sheet()={
    if has(meta.title) or authors.len()>0{
      block(width:100%,strong(article))
      if has(meta.title){block(width:100%,sticky:authors.len()>0,strong(meta.title))}
      if authors.len()>0{
        block(width:100%,names.join([, ]))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
        for a in authors{
          if has(a.at("email",default:"")){block(width:100%,[#a.name: #a.email])}
        }
        item("qualifications",[Author degrees and titles:])
        for a in contacts{block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        item("correspondence_address",[Address:])
        item("correspondence_phone",[Telephone:])
        item("correspondence_fax",[Fax:])
        item("correspondence_orcid",[ORCID:])
        item("trial_registration",[Study registration:])
      }
      if named{
        for (k,label) in (("acknowledgements","Acknowledgments"),("funding","Funding/Support"),("competing-interests","Declaration of interests"),("author-contributions","Author contributions"),("ethics-statement","Ethics approval"),("declaration","Declaration")){section(k,label)}
      }
    }
  }
  if mode=="title"{title-sheet()}
  if mode in ("complete","main"){
    if named{
      title-sheet()
      if has(meta.title) and (has(s("body")) or has(s("abstract"))){pagebreak(weak:true)}
    }
    if has(meta.title) and (not named or has(s("body")) or has(s("abstract"))){block(width:100%,strong(meta.title))}
    {
      set par(leading:15.6pt,spacing:15.6pt)
      section("abstract","Abstract")
    }
    item("trial_registration",[Study registration:])
    if terms.len()>0{block(width:100%,[#strong[Keywords:] #terms.join(", ")])}
    if has(s("body")){
      pagebreak(weak:true)
      if mode=="main"{capture-art(s("body"))}else{s("body")}
      parbreak()
    }
    section("consent","Consent for publication")
    section("data-availability","Data availability")
    section("ai-declaration","Declaration of generative AI and AI-assisted technologies in manuscript preparation")
    
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib()}
    if mode=="main"{render-art(table)}
    if has(s("tables")){
      show figure.where(kind:table): f=>{pagebreak(weak:true);f}
      s("tables");parbreak()
    }
    if has(s("figure-legends")){pagebreak(weak:true);section("figure-legends","Figure legends")}
    if mode=="main"{render-art(image)}
    if has(s("figures")){
      show figure.where(kind:image): f=>{pagebreak(weak:true);f}
      s("figures");parbreak()
    }
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    if has(s("supporting-information")){
      if mode=="complete"{pagebreak(weak:true);section("supporting-information","Supplementary material")}
      else{part-label(oni-export-notice("Supplementary material: Submit this separately.", "补充材料需另交。", "補充材料須另行提交。"))}
    }
  }
  if mode=="supplement"{
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    section("supporting-information","Supplementary material")
    if has(s("supporting-information")){bib()}
  }
}
