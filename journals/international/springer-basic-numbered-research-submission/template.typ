#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])

  let mode = get("document_mode", default: "manuscript")
  let appendix-main=get("appendix_location",default:"main")=="main"
  let is-title = false
  let is-main = mode == "manuscript"
  let named = not meta.is_blind

  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k, title, allow:true, numbered:false) = {
    if allow and has(k) {
      let content = slot(k)
      let cs = content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:if numbered and get("heading_numbering",default:true) {"1.1"}else{none},title) }
      content
      parbreak()
    }
  }
  let field(k, title) = {
    let val=get(k,default:"")
    if val not in ("",none,[]) { [#strong(title) #val]; parbreak() }
  }
  let sections = ()
  let has-abstract=has("abstract")
  let has-body = has("body") or ("introduction","methods","results","discussion","bibliography","tables","figures","appendix").any(has)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set heading(numbering:if get("heading_numbering",default:true) {"1.1"}else{none})
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  show heading.where(level:6): set text(weight:"regular")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:16pt,below:16pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true)
  show raw: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  if mode == "graphical-abstract" {
    set page(paper:"a4",margin:1in,numbering:none)
    set par.line(numbering:none)
    show figure.where(kind:image):f=>f.body
    if has("graphical-abstract"){align(center,slot("graphical-abstract"))}
    return
  }
  let reset-art()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  let appendix-body()={
    if has("appendix") {
      let doc=slot("appendix")
      let nodes=doc.at("children",default:(doc,))
      let ch=0
      counter(heading).update(0)
      set heading(numbering:(..args)=>{let n=args.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}})
      for n in nodes{
        if n.func()==heading and n.depth==1{ch+=1;reset-art();n}
        else{if ch==0 and (n==[] or n==[ ] or n.func()==parbreak or n.func()==linebreak or n.func()==text and n.at("text",default:"").match(regex("^\s*$"))!=none){n;continue};if ch==0{ch=1;reset-art();heading(numbering:(..args)=>[Appendix A])[]};let a=ch;set figure(numbering:i=>numbering("A1",a,i));set math.equation(numbering:i=>[(#numbering("A1",a,i))]);n}
      }
    }
  }
  let supplemental-body()={
    if has("supplementary-material") {
      counter(heading).update(0);reset-art();set heading(numbering:"S1.1");set figure(numbering:"S1");set math.equation(numbering:"(S1)");part("supplementary-material","Supplementary material")
    }
  }
  if mode == "supplement" {
    if not appendix-main{appendix-body()};supplemental-body()
    if (has("supplementary-material") or not appendix-main and has("appendix")) and (has("bibliography") or has("bib_manual")){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)}else{slot("bib_manual")}
    }
  } else {
  if not is-main or not false {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if meta.title != "" { block(below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title)) }
      if authors.len()>0 {
        block(width:100%,below:12pt,{
          for (i,a) in authors.enumerate() {
            if i>0 { [, ] }
            a.name
            let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
            if marks.len()>0 { super(marks.join(",")) }
          }
        })
        for (i,u) in all-units.enumerate() { [#super(str(i+1)) #u]; parbreak() }
        for a in authors {
          let addr=a.at("present_address",default:"")
          let orcid=a.at("orcid",default:"")
          if addr not in (none,"") { [#a.name, Present address: #addr]; parbreak() }
          if orcid not in (none,"") { [#a.name, ORCID: #link(if orcid.starts-with("http") {orcid} else {"https://orcid.org/"+orcid},orcid)]; parbreak() }
        }
        let contacts=authors.filter(a=>a.at("corresponding",default:false))
        if contacts.len()==0 { let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none)); contacts=if eligible.len()>0 {(eligible.first(),)}else{()} }
        for a in authors.filter(q=>q not in contacts) {if a.at("email",default:"") not in (none,""){[#a.name, Email: #link("mailto:"+a.email,a.email)];parbreak()}}
        for a in contacts {
          [*Corresponding author:* #a.name]
          let email=a.at("email",default:"")
          if email not in ("",none) { [, #link("mailto:"+email,email)] }
          parbreak()
        }
      }
      if named {
        field("correspondence_address",[Correspondence address:])
        if has("correspondence") { slot("correspondence"); parbreak() }
        if has("present-address"){[*Present address details:* #slot("present-address")];parbreak()}
      }
      if named { for (k,title) in sections { part(k,title) } }
    }
  } else {
    if meta.title!="" { block(below:12pt, text(size:14pt,weight:"bold",meta.title)) }
  }
  if not is-title {
  if has-abstract {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      heading(numbering:none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
    }
  }
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  let early = get("methods_placement",default:"early")=="early"
  let ordered = (("introduction","Introduction"),)
  if early {ordered.push(("methods","Methods/Experimental"))}
  ordered += (("results","Results"),("discussion","Discussion"),("conclusions","Conclusions"))
  if not early {ordered.push(("methods","Methods/Experimental"))}
  let keys=ordered.map(x=>x.first())
  let match-head(h)={
    if h==none{return ()}
    let label=lower(h.body.at("text",default:""))
    if label in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
    let aliases=(background:"introduction",method:"methods","materials and methods":"methods","experimental":"methods","experimental section":"methods","methods/experimental":"methods","methodology":"methods",conclusion:"conclusions","discussion and conclusions":"discussion")
    if label in ("discussion and conclusion","discussion and conclusions"){return ("discussion","conclusions")}
    let k=aliases.at(label,default:label)
    if k in keys{(k,)}else{()}
  }
  let doc=slot("body")
  let groups=()
  let group=(head:none,items:())
  for n in if has("body"){doc.at("children",default:(doc,))}else{()}{
    if n.func()==heading and n.depth==1{
      if group.head!=none or group.items.len()>0{groups.push(group)}
      group=(head:n,items:())
    }else{group.items.push(n)}
  }
  if group.head!=none or group.items.len()>0{groups.push(group)}
  let represented=groups.map(g=>match-head(g.head)).flatten()
  if represented.len()==0 {
    part("introduction","Introduction",numbered:true)
    if early {part("methods","Methods/Experimental",numbered:true)}
    part("results","Results",numbered:true)
    if has("body"){doc;parbreak()}
    part("discussion","Discussion",numbered:true)
    part("conclusions","Conclusions",numbered:true)
    if not early{part("methods","Methods/Experimental",numbered:true)}
  }else{
    let known=groups.filter(g=>match-head(g.head).len()>0).sorted(key:g=>calc.min(..match-head(g.head).map(k=>keys.position(x=>x==k))))
    let cursor=0
    let rebuilt=()
    for g in groups{
      if match-head(g.head).len()>0{rebuilt.push(known.at(cursor));cursor+=1}else{rebuilt.push(g)}
    }
    let emitted=()
    for g in rebuilt{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,t) in ordered.slice(0,at){
          if k not in represented and k not in emitted and has(k){part(k,t,numbered:true);emitted.push(k)}
        }
      }
      if g.head!=none{g.head}
      for k in matched{
        if k not in emitted and has(k){slot(k);parbreak()}
      }
      g.items.join()
      emitted+=matched
      parbreak()
    }
    for (k,t) in ordered{if k not in emitted and has(k){part(k,t,numbered:true)}}
  }
  part("abbreviations","Abbreviations")
  let decls = (
    ("ethics","Ethics approval and consent to participate",false,false),
    ("consent-publication","Consent for publication",false,false),
    ("data-availability","Availability of data and materials",false,true),
    ("code-availability","Code availability",false,false),
    ("materials-availability","Materials availability",false,false),
    ("declaration-of-generative-ai","Use of generative AI",false,false),
    ("competing-interests","Competing interests",false,true),
    ("funding","Funding",true,true),
    ("author-contributions","Authors’ contributions",true,true),
    ("acknowledgements","Acknowledgements",true,true),
    ("authors-information","Authors’ information",true,false),
  )
  let na = str(get("not_applicable_declarations",default:"")).split(regex("\\s*;\\s*"))
  let available-decls=decls.filter(item=>{
    let (k,title,private,required)=item
    let statement=if named{k}else{"anonymous-"+k}
    (not private or named) and (required or has(statement) or k in na or title in na)
  })
  if available-decls.len()>0{heading(numbering:none)[Declarations]}
  for (k,title,private,required) in available-decls{
    heading(level:2,numbering:none,title)
    let statement=if named{k}else{"anonymous-"+k}
    if has(statement){slot(statement)}else if k in na or title in na{[Not applicable]}
    parbreak()
  }
  if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)}else{slot("bib_manual")}
  }
  part("figure-legends","Figure legends")
  part("tables","Tables")
  part("figures","Figures")
  if not is-main or appendix-main {appendix-body()}
  if not is-main {supplemental-body()}
  if is-main {
    if has("graphical-abstract") {
      block(width:100%,above:6pt,below:6pt,text(style:"italic",export-notice("Graphical abstract is supplied separately.","图形摘要另行提交。","圖形摘要另行提交。")))
    }
    if has("supplementary-material") or not appendix-main and has("appendix") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material is supplied separately.", "补充材料另行提交。", "補充材料另行提交。")))
    }
  }
  if mode=="review-copy" and has("graphical-abstract"){part("graphical-abstract","Graphical abstract")}
  }
  }
}
