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
  let s(k)=slots.at(if meta.is_blind and k in ("consent","data-availability") {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"complete")
  let type-name=g("article_type",d:"original")
  let article=("original":"Research Article","review":"Review Article","case":"Case Report","short":"Short Communication").at(type-name,default:"Research Article")
  let named= not meta.is_blind and mode in ("complete","title","main")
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
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n])
      set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)])
      show heading.where(level:1): h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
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
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup().sorted()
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
        
        for a in contacts{block(width:100%,[#strong[Corresponding author:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        item("correspondence_address",[Address:])
        item("correspondence_phone",[Telephone:])
        item("correspondence_fax",[Fax:])
        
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
    if has(meta.title) and (has(s("abstract")) or has(s("body"))){pagebreak(weak:true)}
    section("abstract","Abstract")
    
    if terms.len()>0{block(width:100%,[#strong[Keywords:] #terms.join(", ")])}
    if has(s("body")){
      
      s("body");parbreak()
    }
    section("consent","Consent for publication")
    section("data-availability","Data availability")
    section("ai-declaration","Declaration of generative AI and AI-assisted technologies in manuscript preparation")
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib()}
    if has(s("tables")){
      show figure.where(kind:table): f=>{pagebreak(weak:true);f}
      s("tables");parbreak()
    }
    if has(s("figure-legends")){pagebreak(weak:true);section("figure-legends","Figure legends")}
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
