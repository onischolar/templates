
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let val(k)=meta.at(k,default:none)
  let some(v)=v!=none and v!=""
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(r=>r.name).filter(some).dedup()
  let tr(u)=records.find(r=>r.name==u and some(r.at("name_en",default:none)))
  let flow(body,sz:10.5pt,advance:16pt,font:zh-serif,indent:0pt,locale:"zh",just:false)={
    set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:locale)
    set par(leading:advance - sz,spacing:advance - sz,first-line-indent:(amount:indent,all:true),justify:just)
    body
  }
  let fld(k,v,sticky:false)=if some(v) {block(sticky:sticky,above:4pt,[#strong(k)#v])}
  let sec(s)=block(sticky:true,above:10pt,below:6pt,text(font:zh-sans,weight:"bold",s))
  let credits(en:false)={
    let k=if en {"name_en"}else{"name"}
    let aa=authors.filter(a=>some(a.at(k,default:none)))
    let uu=units.filter(u=>not en or tr(u)!=none)
    if aa.len()>0 {align(center,block(sticky:true,below:5pt,aa.map(a=>{
      let n=a.affiliation_list.map(u=>u.name).dedup().filter(x=>x in uu).map(x=>str(units.position(y=>x==y)+1))
      [#a.at(k)#if units.len()>1 and n.len()>0 {super(n.join(","))}]
    }).join(if en {", "}else{"，"})))}
    if uu.len()>0 {align(center,block(sticky:true,below:6pt,uu.map(u=>[
      #if units.len()>1 {[#(units.position(x=>x==u)+1). ]}#if en {tr(u).name_en}else{u}
    ]).join(if en {"; "}else{"；"})))}
  }
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>=4 {numbering("（1）",n.last())}else{n.map(str).join(".")}
  })
  show heading:set block(sticky:true,above:9pt,below:5pt)
  show heading:set text(font:zh-sans,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt)
  set table(stroke:.45pt+black,inset:(x:4pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt)
  align(center,block(sticky:true,below:7pt,text(font:zh-sans,size:16pt,weight:"bold",meta.title)))
  if some(val("subtitle")) {align(center,block(sticky:true,below:6pt,text(size:13pt,[——#val("subtitle")])) )}
  if named {flow(credits())}
  flow({
    fld("提要：",slots.at("abstract",default:none),sticky:meta.keywords_list.len()>0)
    if meta.keywords_list.len()>0 {fld("关键词：",meta.keywords_list.join("；"))}
  })
  if some(val("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    show:flow.with(font:latin-serif,locale:"en")
    if some(val("title_en")) {align(center,block(sticky:true,above:9pt,below:6pt,text(size:14pt,weight:"bold",val("title_en"))))}
    if named {credits(en:true)}
    fld("Abstract: ",slots.at("abstract-en",default:none),sticky:meta.keywords_en_list.len()>0)
    if meta.keywords_en_list.len()>0 {fld("Keywords: ",meta.keywords_en_list.join("; "))}
  }
  if named {flow(fld("基金项目：",val("funding")),sz:9pt,advance:14pt)}
  flow(slots.body,indent:2em,just:true)
  if slots.bibliography not in (none,[]){
    sec([参考文献])
    show:flow.with(sz:9pt,advance:14pt)
    slots.at("bib_manual", default: none)
    for e in slots.bib_entries {
      block(width:100%,inset:(left:18pt),below:5pt,{
        set par(first-line-indent:(amount:-18pt,all:true))
        [#if e.target!=none {[#metadata(none)#label(e.target)]}#if e.label!=none {e.label;h(.35em)}#e.body]
      })
    }
  }
  if "appendix" in slots {
    let appendix-content = slots.appendix
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        flow(appendix-content,indent:2em,just:true)
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named {
    let pick(k,i)=if some(val(k)) {val(k).split("\n").at(i,default:"")}else{""}
    for (i,a) in authors.enumerate() {
      let fs=(("职务职称","author_titles"),("电子邮箱","author_emails"),("手机号","author_mobiles"))
        .map(((s,k))=>(s,pick(k,i))).filter(((_,x))=>some(x))
      if fs.len()>0 {flow(fld([#a.name：],fs.map(((s,x))=>[#s：#x]).join("；")),sz:9pt,advance:14pt)}
    }
  }
}
