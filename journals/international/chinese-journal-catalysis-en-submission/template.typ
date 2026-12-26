#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let serif=(..latin-serif,..zh-serif)
  let has(k)=k in slots
  let bar(s,c)=block(below:4pt,breakable:true,{strong(s);h(.4em);c})
  let names(zh:false,affiliations:true)={
    let display-name(a)=if zh{
      let v=a.at("name_zh",default:"")
      if v!=""{v}else if a.name.match(regex("[\\p{Han}]"))!=none{a.name}else{""}
    }else{if a.at("name_en",default:"")!=""{a.name_en}else{a.name}}
    let au-units(a)=a.affiliation_list.map(u=>u.name).filter(u=>u!="").dedup()
    let units=authors.map(au-units).flatten().dedup()
    let registry=authors.map(a=>a.affiliation_list).flatten()
    let shown(u)=if zh{u}else{
      let v=registry.find(a=>a.name==u and a.at("name_en",default:"")!="")
      if v==none{u}else{v.name_en}
    }
    let rows=authors.filter(a=>display-name(a)!="")
    if rows.len()>0{
      block(below:5pt,rows.map(a=>{
        let marks=au-units(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
        let contact=get(if zh{"corresponding_author_zh"}else{"corresponding_author"})
        display-name(a)
        if affiliations and marks!="" and units.len()>1{super(marks)}
        if affiliations and contact!="" and display-name(a)==contact{super("*")}
      }).join(if zh{[，]}else{[, ]}))
      if affiliations{
        for (i,u) in units.enumerate(){
          block(below:3pt,text(style:"italic",{
            if units.len()>1{super(str(i+1));h(.45em)}
            shown(u)
          }))
        }
      }
    }
  }
  let contacts(zh:false)={
    if get("received_date")!=""{bar(if zh{[收稿日期：]}else{[Received:]},get("received_date"))}
    if not blind{
      let person=get(if zh{"corresponding_author_zh"}else{"corresponding_author"})
      let email=get("corresponding_email")
      let phone=get("corresponding_phone")
      let fax=get("corresponding_fax")
      let words=(if person!=""{person},if phone!=""{[(#if zh{[电话：]}else{[Tel.: ]}#phone)]},if fax!=""{[(#if zh{[传真：]}else{[Fax: ]}#fax)]},if email!=""{[E-mail: #link("mailto:"+email,email)]}).filter(x=>x!=none)
      if words.len()>0{bar(if zh{[通讯作者：]}else{[Corresponding author:]},words.join([; ]))}
      if zh and get("funding_zh")!=""{bar([基金资助：],get("funding_zh"))}
      if not zh and has("funding"){bar([Funding:],slots.funding)}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:12.7mm,numbering:"1",number-align:bottom+center)
  set text(font:serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:6pt,spacing:6pt)
  set heading(numbering:"1.1.")
  show heading:it=>block(sticky:true,above:10pt,below:6pt,{
    if it.numbering!=none{context [#counter(heading).display(it.numbering)#h(.5em)]}
    strong(it.body)
  })
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[Fig.],placement:none)
  show figure.where(kind:table):set figure(supplement:[Table],placement:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show table:set text(size:10pt)
  set table(inset:(x:4pt,y:3pt),align:left)
  show regex("[!-~]{63,}"): x=>x.text.clusters().chunks(12).map(a=>a.join("")).join(sym.zws)
  block(sticky:true,below:7pt,text(size:16pt,weight:"bold",meta.title))
  names()
  if has("abstract-en"){bar([Abstract],slots.at("abstract-en"))}
  else if has("abstract"){bar([Abstract],slots.abstract)}
  let keys=if meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}
  if keys.len()>0{bar([Keywords],keys.join("; "))}
  contacts()
  {
  set par(first-line-indent:(amount:18pt,all:true))
  show heading:set par(first-line-indent:0pt)
  show figure.caption:set par(first-line-indent:0pt)
  show table:set par(first-line-indent:0pt)
  for (key,label) in (("introduction","Introduction"),("methods","Experimental"),("results","Results"),("discussion","Discussion")){
    if has(key){let intro-content=slots.at(key)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not intro-titled{heading(label)};intro-content}
  }
  slots.body
  for (key,label) in (("conclusions","Conclusions"),("nomenclature","Nomenclature"),("acknowledgements","Acknowledgments")){
    if has(key) and (key!="acknowledgements" or not blind){if key=="conclusions"{let section-content=slots.at(key)
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      for it in section-nodes {
        if it.func()==heading and it.depth==1 { {set heading(numbering:none);it} } else {it}
      }
    } else { heading(numbering:none,label);section-content }}else{heading(numbering:none,label);slots.at(key)}}
  }
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){heading(numbering:none)[References];render-bib(slots.bibliography)}
  if has("graphical-abstract"){
    heading(numbering:none)[Graphical Abstract]
    block(sticky:true,strong(meta.title))
    names(affiliations:false)
    if not blind and get("graphical_institutions")!=""{block(text(style:"italic",get("graphical_institutions")))}
    slots.at("graphical-abstract")
  }
  let extended=if has("abstract-zh"){slots.at("abstract-zh")}else if has("abstract") and has("abstract-en"){slots.abstract}
  if get("title_zh")!="" or extended!=none{
    set text(lang:"zh")
    if get("title_zh")!=""{block(sticky:true,below:8pt,text(size:16pt,weight:"bold",get("title_zh")))}
    names(zh:true)
    if extended!=none{bar([摘要：],extended)}
    let zk=get("keywords_zh").split(regex("[;；]")).filter(x=>x!="")
    if zk.len()>0{bar([关键词：],zk.join("；"))}
    contacts(zh:true)
  }
  if has("appendix"){heading(numbering:none)[Appendix];slots.appendix}
}
