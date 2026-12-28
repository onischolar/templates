#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let brief=g("article_kind")=="brief"
  let aa=if named{meta.authors}else{()}
  let units=aa.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name)).dedup(key:u=>u.name)
  let all-units=aa.map(a=>a.affiliation_list).flatten()
  let en-unit(n)=all-units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let names(english:false)=aa.filter(a=>not english or has(a.at("name_en",default:""))).map(a=>{
    let n=if english{a.name_en}else{a.name}
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#n#if (units.len()>1 and ids.len()>0) or (a.at("corresponding",default:false)){super([#if units.len()>1 and ids.len()>0{ids.join(",")}#if a.at("corresponding",default:false){text("*")}])}]
  }).join(h(.65em))
  let addr(english:false)=units.enumerate().filter(((i,u))=>not english or en-unit(u.name)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if english{en-unit(u.name).name_en}else{u.name}
  ]).join(if english{[; ]}else{[；]})
  let face=(..zh-serif,..latin-serif).dedup()
  let sans=(..zh-sans,..latin-sans).dedup()
  let kai=(..zh-kai,..latin-serif).dedup()
  let fang=(..zh-fangsong,..latin-serif).dedup()
  let title-row(content,size:10.5pt,font:face,strong:false,aligning:center,above:3.2pt,below:3.2pt)=block(width:100%,above:above,below:below,{
    set par(first-line-indent:0pt,justify:aligning==left,leading:.5*size,spacing:.5*size)
    align(aligning,text(font:font,size:size,weight:if strong{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt,content))
  })
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:24mm,top:25mm,bottom:25mm),numbering:"1",number-align:center+bottom,footer-descent:18pt)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:8pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(size:8pt,font:face,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  let notes=if named{
    let details=g("corresponding_details")
    let corr=aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")) and (not has(details) or not str(details).contains(a.email))).map(a=>[#a.name；E-mail：#a.email])
    let contact=(if has(details){(details,)}else{()})+corr
    let rows=(
      if has(g("funding")){[基金项目：#g("funding")]}else{none},
      if contact.len()>0{[\* 通信作者（Author for correspondence）：#contact.join([；])]}else{none},
      if has(g("received_date")){[收稿日期：#g("received_date")]}else{none}
    ).filter(has)
    if rows.len()>0{block(width:100%,breakable:true,{
      set text(font:face,size:8pt,top-edge:8pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      line(length:40mm,stroke:.5pt);v(3pt);rows.join(linebreak())
    })}
  }
  title-row(meta.title,size:16pt,font:sans,strong:true,above:8pt,below:8pt)
  if aa.len()>0{title-row(names(),size:14pt,font:fang)}
  if units.len()>0{title-row([（#addr()）],size:9pt)}
  if not brief and has(s("abstract")){title-row([#text(font:sans,weight:"bold")[摘要：]#s("abstract")],font:kai,size:10.5pt,aligning:left)}
  if not brief and meta.keywords_list.len()>0{title-row([#text(font:sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:kai,size:10.5pt,aligning:left)}
  if named and has(g("doi")){title-row([DOI: #g("doi")],size:9pt,aligning:left)}
  if has(g("title_en")){title-row(g("title_en"),size:14pt,font:latin-serif,strong:true,above:8pt,below:5pt)}
  if aa.any(a=>has(a.at("name_en",default:""))){title-row(names(english:true),font:latin-serif,size:11pt)}
  if units.any(u=>en-unit(u.name)!=none){title-row([(#addr(english:true))],font:latin-serif,size:9pt)}
  if not brief and has(s("abstract-en")){title-row([#text(font:latin-serif,weight:"bold")[Abstract:] #s("abstract-en")],font:latin-serif,size:10.5pt,aligning:left)}
  if not brief and meta.keywords_en_list.len()>0{title-row([#text(font:latin-serif,weight:"bold")[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt,aligning:left)}
  context if has(notes){
    let height=measure(notes,width:162mm).height
    if height<=130pt{place(bottom,float:true,clearance:8pt,notes)}else{notes}
  }
  let body=s("body")
  set heading(numbering:"1.1")
  show heading:h=>block(width:100%,sticky:true,above:5.25pt,below:5.25pt,{
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
    text(h,size:10.5pt,font:if h.level==1{sans}else{face},weight:"bold")
  })
  set figure(gap:5pt,placement:none)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
    text(c,size:9pt,font:face,weight:"bold")
  }))

  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none {f}
    else{
      let tail=if bits.len()>1{bits.slice(1).join()}else{[]}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Fig. #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(left,text(size:9pt,[注：#x.body.body]))};tail}
      let full=align(center,{bits.first();v(5pt);f.caption;text(size:9pt,weight:"bold",translation);note})
      block(width:100%,above:10pt,below:10pt,full)
    }
  }
  set table(stroke:(_,y)=>(top:if y==0{.8pt},bottom:if y==0{.4pt}),align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:1pt)
  show table:t=>align(center,block(breakable:true,stroke:(bottom:.8pt),t))
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=bits.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Table #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(left,text(size:9pt,[注：#x.body.body]))};tail}
      let carry=block(width:100%,above:10pt,below:10pt,breakable:t.children.len()>9,{
        block(width:100%,sticky:true,above:0pt,below:5pt,{f.caption;align(center,text(font:face,size:9pt,weight:"bold",translation))})
        {show block:set block(breakable:true);t}
        note
      })
      carry
    }
  }
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){
    show heading.where(level:1):h=>context {
      let first=query(heading.where(level:1)).first(default:none)
      if h.body==[引言] and first!=none and h.location()==first.location() {counter(heading).update(0)}else{h}
    }
    s("body")
  }
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(s("appendix")){ render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")){title-row([致谢：#s("acknowledgements")],aligning:left)}
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:8pt,below:8pt,align(center,text(font:sans,size:10.5pt,weight:"bold")[参考文献（References）]))
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and x.last()!="")
    let entries=slots.at("bib_entries",default:())
    let plain(c)= {
      let f=c.fields()
      if "text" in f {str(f.text)}
      else if "children" in f {f.children.map(plain).join("")}
      else if "body" in f {plain(f.body)}
      else {""}
    }
    let numbered=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%A4%8D%E7%89%A9%E4%BF%9D%E6%8A%A4%E5%AD%A6%E6%8A%A5/%E6%A4%8D%E7%89%A9%E4%BF%9D%E6%8A%A4%E5%AD%A6%E6%8A%A5.csl") and entries.any(e=>e.label!=none)
    let modified=entries.map(e=>{
      let o=overrides.find(x=>x.first()==e.key)
      if o!=none{e.insert("body",text(o.last()))}
      if not numbered {e.insert("label",none)}
      e
    })
    let items=if numbered {modified}else{modified.sorted(key:e=>lower(plain(e.body)))}
    set text(size:9pt)
    set par(justify:false)
    render-bib(slots.at("bib_manual", default: none),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
    if items.len()>0{oni-bib-default(mode:"hanging",entries:items,leading:4.5pt,entry-spacing:4.5pt)}
  }
}
