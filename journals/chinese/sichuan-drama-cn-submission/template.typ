#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  show:oni-academic-defaults
  let authors=if meta.is_blind{()}else{meta.authors}
  let get(k)=meta.at(k,default:none)
  let has(v)=v!=none and v!="" and v!=[]
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(has).dedup()
  let tr(u)=records.find(r=>r.name==u and has(r.at("name_en",default:none)))
  let flow(body,font:zh-serif,sz:12pt,baseline:18pt,indent:0pt,just:false,language:"zh")={
    set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:language)
    set par(first-line-indent:(amount:indent,all:true),leading:baseline - sz,spacing:baseline - sz,justify:just)
    body
  }
  let centerline(body,sz:12pt,font:zh-serif,after:6pt,bold:false)=align(center,block(sticky:true,below:after,flow(text(weight:if bold{"bold"}else{"regular"},body),font:font,sz:sz,baseline:20pt)))
  let people(en:false)={
    let k=if en{"name_en"}else{"name"}
    let use=authors.filter(a=>has(a.at(k,default:none)))
    let visible=units.filter(u=>not en or tr(u)!=none)
    let font=if en {latin-serif}else{zh-serif}
    if use.len()>0 {
      centerline(use.map(a=>{
        let ids=a.affiliation_list.map(r=>r.name).dedup().filter(u=>u in visible).map(u=>str(units.position(v=>v==u)+1))
        [#a.at(k)#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
      }).join(if en{", "}else{"，"}),font:font,after:4pt)
    }
    if visible.len()>0 {
      let parts=visible.map(u=>[
        #if units.len()>1 {[(#(units.position(v=>v==u)+1)) ]}#if en {tr(u).name_en}else{u}
      ]).join(if en{"; "}else{"；"})
      centerline(if en{[(#parts)]}else{[（#parts）]},sz:10.5pt,font:font)
    }
  }
  let field(k,v)=if has(v){block(above:6pt,[#strong(k)#v])}
  let mark=<scxj-endnote>
  let ank(i)=label("scxj-note-"+str(i))
  let single-ref(c)=not other-style and c.func()==link and repr(c.dest).starts-with("<oni-ref-")
  let key(c)=if single-ref(c){c.dest}else{none}
  let unnest(c)=if c.func()==footnote{unnest(c.body)}
    else if c.has("children"){c.children.map(unnest).join()}
    else {c}
  let ref-targets(c)=if single-ref(c){(c.dest,)}
    else if c.func()==footnote{ref-targets(c.body)}
    else if c.has("children"){c.children.map(ref-targets).flatten().dedup()}
    else if c.has("body"){ref-targets(c.body)}
    else {()}
  let sig(i)=numbering("①",i)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: _=>[]
  set heading(numbering:none)
  show heading:set text(font:zh-sans,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:10pt,below:6pt)
  set table(stroke:.45pt,inset:(x:4pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt)
  centerline(meta.title,sz:18pt,bold:true)
  if has(get("subtitle")){centerline([——#get("subtitle")],sz:14pt)}
  people()
  if has(get("title_en")){centerline(get("title_en"),sz:14pt,font:latin-serif,bold:true)}
  people(en:true)
  flow({
    field("摘  要：",slots.at("abstract",default:none))
    if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  })
  flow({
    field("Abstract: ",slots.at("abstract-en",default:none))
    if meta.keywords_en_list.len()>0{field("Key words: ",meta.keywords_en_list.join("; "))}
  },font:latin-serif,sz:10.5pt,baseline:16pt,language:"en")
  {
    show footnote:n=>context {
      let a=query(selector(mark).before(here(),inclusive:false))
      let i=a.len()+1
      let ours=key(n.body)
      let first=if ours!=none {a.find(p=>p.value.key==ours)}else{none}
      let j=if first==none{i}else{query(selector(mark).before(first.location(),inclusive:false)).len()+1}
      [#metadata((key:ours,body:n.body))#mark#super(link(ank(j),sig(i)))]
    }
    flow(slots.body,indent:2em,just:true)
    if "appendix" in slots{
      block(sticky:true,above:13pt,below:6pt,strong[附录])
      flow(slots.appendix,indent:2em,just:true)
    }
  }
  if not meta.is_blind and has(slots.at("acknowledgements",default:none)){block(sticky:true,above:13pt,below:6pt,strong[致谢]);flow(slots.acknowledgements,indent:2em,just:true)}
  context {
    let notes=query(mark)
    if notes.len()>0 {
      block(sticky:true,above:14pt,below:7pt,strong[注释])
      let targets=()
      for (i,n) in notes.enumerate() {
        let k=n.value.key
        if k==none or not notes.slice(0,i).any(m=>m.value.key==k){
          let group=if k==none {((i,n),)}else{notes.enumerate().filter(((j,m))=>m.value.key==k)}
          let first-ref=group.map(((j,m))=>ref-targets(m.value.body)).flatten().dedup().filter(x=>x not in targets)
          targets+=first-ref
          flow(block(below:5pt,[
            #metadata(none)#ank(i+1)
            #for x in first-ref{[#metadata(none)#x]}
            #for (j,m) in group{link(m.location(),sig(j+1))}
            #h(.35em)#group.map(((j,m))=>unnest(m.value.body)).join(linebreak())
          ]),sz:10.5pt,baseline:15.5pt)
        }
      }
    }
  }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let lang = meta.at("lang", default:"zh-CN")
    let notice = if lang in ("zh-TW","zh-HK","zh-Hant") { [本刊採隨文註釋，不列文末參考文獻表。手錄書目仍保留於原稿，請將相關條目移入相應註釋。] }
      else if meta.at("lang_code",default:"zh")=="zh" { [本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。] }
      else { [This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.] }
    block(width:100%,above:5pt,below:5pt,text(notice))
  }
  if not meta.is_blind {
    flow({
      field("作者简介：",get("bios"))
      field("基金项目：",get("funding"))
      field("联系电话：",get("phone"))
      field("通讯地址：",get("address"))
      field("电子邮箱：",get("contact_email"))
    },sz:10.5pt,baseline:15.5pt)
  }
}
