#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:), slots:(:))={
  show:oni-academic-defaults
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let aa=if b{()}else{meta.authors}
  let units=aa.map(a=>a.affiliation).filter(a=>a!="").dedup()
  let en-names=p("authors_en").split("\n")
  let en-units=p("affiliations_en").split("\n")
  let corr=aa.find(a=>a.name==p("corresponding_author"))
  let full=170mm
  let frame=(paper:"a4",margin:(x:20mm,y:25mm),header:none,numbering:none)
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(font:zh-serif,size:9pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:22.2pt,spacing:22.2pt,justify:true)
  set columns(gutter:36pt)
  show regex("[!-~]{44,}"): s=>s.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  let text-row(c,size:9pt,font:zh-serif,step:31.2pt,centered:false,indent:0pt,bold:false)=block(width:100%,{
    set text(size:size,font:font,top-edge:1em,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:(amount:indent,all:true),leading:step - size,spacing:step - size,justify:not centered)
    if centered{align(center,c)}else{c}
  })
  let data(l,c,en:false)=if c not in (none,"",[]){
    text-row([#text(l,font:if en{latin-serif}else{zh-sans},weight:"bold")#c],
      font:if en{latin-serif}else{zh-serif},indent:21pt)
  }
  let nn(en:false)=aa.enumerate().map(((i,a))=>{
    let name=if en{en-names.at(i,default:"")}else{a.name}
    let u=units.position(x=>x==a.affiliation)
    if name!=""{[#name#super([#if u!=none{str(u+1)}#if corr!=none and a==corr{[\*]}])]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)=units.enumerate().map(((i,u))=>{
    let name=if en{en-units.at(i,default:"")}else{u}
    if name!=""{[#(i+1)#if en{[. ]}else{[．]}#name]}else{[]}
  }).filter(x=>x!=[]).join(if en{[; ]}else{[；]})
  let front={
    v(11pt)
    text-row(meta.title,size:22pt,step:29pt,centered:true,bold:true)
    if nn() not in (none,[]){text-row(nn(),size:12pt,font:zh-kai,step:20.8pt,centered:true)}
    if affiliations() not in (none,[]){text-row([（#affiliations()）],size:7.5pt,step:15.6pt,centered:true)}
    if "abstract" in slots{data([摘　要：],slots.abstract)}
    data([关键词：],meta.keywords_list.join("；"))
    data([基金项目：],p("funding"))
    data([中图分类号：],g("clc"))
    data([文章编号：],p("article_number"))
    data([网址：],p("url"))
    data([DOI: ],p("doi"),en:true)
    if g("title_en")!=""{v(6pt);text-row(g("title_en"),size:14pt,font:latin-serif,step:20.8pt,centered:true,bold:true)}
    if nn(en:true) not in (none,[]){text-row(nn(en:true),font:latin-serif,step:15.6pt,centered:true)}
    if affiliations(en:true) not in (none,[]){text-row([(#affiliations(en:true))],size:7.5pt,font:latin-serif,step:15.6pt,centered:true)}
    if "abstract-en" in slots{v(4pt);data([Abstract: ],slots.at("abstract-en"),en:true)}
    data([Keywords: ],meta.keywords_en_list.join("; "),en:true)
    data([Foundation Item(s): ],p("funding_en"),en:true)
    v(6pt)
  }
  let comments=(
    if p("received")!=""{[收稿日期：#p("received")]}else{[]},
    if p("accepted")!=""{[录用日期：#p("accepted")]}else{[]},
    if p("editor")!=""{[责任编委：#p("editor")]}else{[]},
  ).filter(x=>x!=[]).join([；])
  let note={
    if comments not in (none,[]){text-row(comments,size:7.5pt,step:15.6pt)}
    if corr!=none{
      let address=corr.at("email",default:"")
      text-row([\*通信作者：#corr.name#if address!=""{[（#link("mailto:"+address,address)）]}],size:7.5pt,step:15.6pt)
    }
  }
  let needs-note=comments not in (none,[]) or corr!=none
  set page(..frame,columns:2,footer:none)
  context {
    let h=if needs-note{measure(note,width:full).height}else{0pt}
    let front-height=measure(front,width:full).height
    let can-float=front-height+h < 128mm
    if not can-float{
      set page(..frame,columns:1,footer:none)
      front
      let keep-note=needs-note and front-height+h < 245mm
      if keep-note{v(1fr);note}
      set page(..frame,columns:2,footer:none)
      if needs-note and not keep-note{place(bottom,scope:"parent",float:true,clearance:7pt,note)}
    }else{
      place(top,scope:"parent",float:true,clearance:0pt,front)
      if needs-note{place(bottom,scope:"parent",float:true,clearance:7pt,note)}
    }
  }
  set heading(numbering:(..xs)=>{
    let n=xs.pos()
    (str(n.first()-1),..n.slice(1).map(str)).join(".")
  })
  show heading: set text(font:zh-sans,size:9pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(size:10.5pt)
  show heading: set block(above:9pt,below:5pt,sticky:true)
  show heading: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption: set text(size:7.5pt,font:zh-sans)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set figure.caption(separator:h(.55em))
  show figure.where(kind:table):set figure.caption(position:top)
  show table: set text(size:7.5pt)
  show table: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set table(inset:(x:2pt,y:3pt),stroke:(x,y)=>(top:if y < 2{.5pt},bottom:none))
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  slots.body
  if "appendix" in slots{
   heading(numbering:none)[附录]
   counter(heading).update(0)
   set heading(numbering:"A.1")
   slots.appendix
  }
  if not b and "acknowledgements" in slots{
    text-row([#text([致谢],font:zh-sans,weight:"bold")#h(.6em)#slots.acknowledgements],step:15.6pt)
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    align(center,heading(numbering:none)[参考文献])
    let bb=slots.bib_entries
    let tr=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
    let body=slots.bibliography
    if tr.len()>0 and bb.len()>0{
      let mode="plain"
      let ps=if body.func()==[].func(){body.children}else{(body,)}
      let match=("plain","grid","hanging").find(m=>ps.contains(oni-bib-default(mode:m,entries:bb)))
      if match!=none{
        let i=ps.position(x=>x==oni-bib-default(mode:match,entries:bb))
        let translated=bb.map(e=>{
          let pair=tr.find(k=>k.first()==e.key)
          if e.lang=="zh" and pair!=none{e.insert("body",[#e.body#linebreak()#text(pair.last(),font:latin-serif)])}
          e
        })
        body=ps.slice(0,i).join()+oni-bib-default(mode:match,entries:translated)+ps.slice(i+1).join()
      }
    }
    render-bib(body,size:7.5pt,leading:8.1pt,entry-spacing:0pt)
  }
  if not b and "biography" in slots{
    text-row([#text([作者简介],font:zh-sans,weight:"bold")#h(.6em)#slots.biography],step:15.6pt)
  }
}
