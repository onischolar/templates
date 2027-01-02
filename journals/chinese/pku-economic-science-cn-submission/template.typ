#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let val(k)=meta.at(k,default:none)
  let present(v)=v!=none and v!=""
  let primary(a)=a.affiliation_list.at(0,default:none)
  let a-names=authors.map(primary).filter(present)
  let units=a-names.map(x=>x.name).filter(present).dedup()
  let translated(u)=a-names.find(a=>a.name==u and present(a.at("name_en",default:none)))
  let flow(body,font:zh-serif,sz:10.5pt,advance:(10.5pt * 1.15),indent:0pt,just:false,locale:"zh")={
    set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:locale)
    set par(leading:advance - sz,spacing:advance - sz,first-line-indent:(amount:indent,all:true),justify:just)
    body
  }
  let group(en:false)={
    let k=if en {"name_en"}else{"name"}
    let aa=authors.filter(a=>present(a.at(k,default:none)))
    let uu=units.filter(u=>not en or translated(u)!=none)
    if aa.len()>0 {
      align(center,block(sticky:true,above:4pt,below:5pt,flow(aa.map(a=>{
        let p=primary(a)
        [#a.at(k)#if units.len()>1 and p!=none and p.name in uu {super(str(units.position(u=>u==p.name)+1))}]
      }).join(if en {", "}else{"，"}),font:if en {latin-serif}else{zh-sans},sz:if en {12pt}else{13pt},advance:17pt,locale:if en {"en"}else{"zh"})))
    }
    if uu.len()>0 {
      align(center,block(sticky:true,below:6pt,flow({
        for u in uu {
          block(above:2pt,below:2pt,[
            #if en {"("}else{"（"}#if units.len()>1 {[(#(units.position(x=>x==u)+1)) ]}#if en {translated(u).name_en}else{u}#if en {")"}else{"）"}
          ])
        }
      },font:if en {latin-serif}else{zh-kai},sz:12pt,advance:16pt,locale:if en {"en"}else{"zh"})))
    }
  }
  let supplied-ack=slots.at("acknowledgements",default:none)
  let band=("title_note","secondary_unit_note").map(val).filter(v=>named and present(v))
  let band=band + if named and supplied-ack not in (none,"",[],[ ]) {([致谢：#supplied-ack],)}else{()}
  let label-field(k,v,sticky:false)=if present(v) {block(sticky:sticky,above:4pt,[#text(font:zh-sans,weight:"bold",k)#v])}
  let section(title)=block(sticky:true,above:9pt,below:5pt,text(font:zh-sans,weight:"bold",size:10.5pt,title))
  let jel=if present(val("jel")) {val("jel").split(";").filter(present)}else{()}
  set page(width:184mm,height:260mm,margin:(x:20mm,y:19mm),header:none,footer:none)
  set document(title:meta.title,author:authors.map(x=>x.name))
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    numbering(if n.len()==1 {"一、"}else if n.len()==2 {"（一）"}else if n.len()==3 {"1."}else if n.len()==4 {"（1）"}else{"第一，"},n.last())
  })
  show heading:set block(sticky:true,above:9pt,below:5pt)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(font:zh-sans,size:13pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt)
  show table:set text(font:zh-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set table(stroke:.45pt,inset:(x:4pt,y:3pt))
  align(center,block(sticky:true,below:7pt,[
    #text(font:zh-sans,size:18pt,weight:"bold",meta.title)#if band.len()>0 {footnote(numbering:_=>"*",band.join(linebreak()))}
  ]))
  if present(val("subtitle")) {align(center,block(sticky:true,below:6pt,text(font:zh-serif,size:15pt,[——#val("subtitle")])) )}
  group()
  flow({
    label-field("摘  要：",slots.at("abstract",default:none),sticky:meta.keywords_list.len()>0)
    if meta.keywords_list.len()>0 {label-field("关键词：",meta.keywords_list.join("  "))}
  },font:zh-kai,advance:15pt)
  if present(val("clc")) or jel.len()>0 {
    flow(block(above:4pt,below:7pt,[
      #if present(val("clc")) {[中图分类号：#val("clc")]}#if present(val("clc")) and jel.len()>0 {h(2em)}#if jel.len()>0 {[JEL分类号：#jel.join("  ")]}
    ]),advance:15pt)
  }
  flow(slots.body,indent:2em,just:true)
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
    section([参考文献：])
    flow((slots.at("bib_manual", default: none)),font:zh-serif,sz:9pt,advance:13.5pt)
    for (idx,e) in (if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{slots.bib_entries.sorted(key:e=>e.at("order",default:e.index))}).enumerate() {
      flow(block(width:100%,inset:(left:16pt),below:4.5pt,{
        set par(first-line-indent:(amount:-16pt,all:true))
        [#if e.target!=none {[#metadata(none)#label(e.target)]}#if e.label!=none{e.label}else{[#(idx+1).]} #e.body]
      }),font:if e.lang=="zh" {zh-serif}else{latin-serif},sz:9pt,advance:13.5pt,locale:if e.lang=="zh" {"zh"}else{"en"})
    }
  }
  if present(val("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    show:flow.with(font:latin-serif,locale:"en",advance:15pt)
    if present(val("title_en")) {align(center,block(sticky:true,above:10pt,below:6pt,text(size:14pt,weight:"bold",val("title_en"))))}
    group(en:true)
    if "abstract-en" in slots {block(above:4pt,[#strong[Abstract: ]#slots.at("abstract-en")])}
    if meta.keywords_en_list.len()>0 {block(above:4pt,[#strong[Keywords: ]#meta.keywords_en_list.join("; ")])}
    if jel.len()>0 {block(above:4pt,[#strong[JEL Classification: ]#jel.join("; ")])}
  }
  if "appendix" in slots {{
      let ap-content=slots.appendix
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        flow(run.join(),indent:2em,just:true)
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
}
