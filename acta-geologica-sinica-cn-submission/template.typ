#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let p=if meta.is_blind{()}else{meta.authors}
  let font=zh-serif
  let registry=p.map(a=>a.at("affiliation_list",default:())).flatten()
  let us(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(v=>v not in ("",none)).dedup()
  let units=p.map(us).flatten().dedup()
  let mid(it,f:font,z:12pt,w:"regular")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    text(font:f,size:z,weight:w,it)
  }))
  let line(k,it,f:font)=block(width:100%,{
    set text(font:f)
    set par(first-line-indent:0pt)
    [#strong(k)#it]
  })
  let names(english:false)={
    let authors=if english{p.filter(a=>a.at("name_en",default:"")!="")}else{p}
    if authors.len()>0{
      mid(authors.map(a=>{
        let no=us(a).map(u=>str(units.position(x=>x==u)+1))
        [#if english{a.name_en}else{a.name}#if no.len()>0{super(no.join(","))}]
      }).join(if english{", "}else{"，"}),f:if english{latin-serif}else{font})
    }
    let fallback=g("affiliations_en").split(regex("[;；]"))
    let data=units.enumerate().map(((i,u))=>{let v=registry.find(x=>x.at("name",default:"")==u and x.at("name_en",default:"") not in ("",none));
let x=if not english{u}else if v!=none{v.name_en}else{fallback.at(i,default:"")};
if x!=""{[#super(str(i+1))#x]}}).filter(x=>x!=none)
    if data.len()>0{mid(data.join(if english{"; "}else{"；"}),f:if english{latin-serif}else{font},z:10.5pt)}
  }
  set page(paper:"a4",margin:(x:22.5mm,y:25.4mm))
  set document(title:meta.title,author:p.map(a=>a.name))
  set text(font:font,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,weight:"bold")
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure.caption(separator:h(.5em))
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption:set text(size:10.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  mid(meta.title,z:18pt,w:"bold"); names()
  let notes=if meta.is_blind{()}else{(([基金项目：],g("funding")),([通讯作者：],g("correspondence"))).filter(x=>x.at(1)!="")}
  if notes.len()>0{
    footnote(numbering:_=>[],{for (k,v) in notes{line(k,v)}})
    counter(footnote).update(0)
  }
  if s("abstract")!=[]{line([内容提要：],s("abstract"))}
  if meta.keywords_list.len()>0{line([关键词：],meta.keywords_list.join("；"))}
  let body=s("body")
  for x in body.at("children",default:(body,)){
    if x.func()==heading and x.body==[引言]{
      let target=x.at("label",default:none)
      if target!=none{[#metadata(none)#target]}
    }
    else{x}
  }
  if s("appendix")!=[]{heading(numbering:none)[附录];s("appendix")}
  if not meta.is_blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=slots.at("bib_entries",default:())
  let bk(k,entries,manual:[])=if entries.len()>0 or manual!=[]{
    heading(numbering:none,k)
    {set text(size:10.5pt);set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt);manual}
    for e in entries{
      block(width:100%,breakable:true,{
        set text(size:10.5pt)
        set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        e.body
      })
    }
  }
  bk([References],refs.filter(e=>e.lang=="en"))
  let other=refs.filter(e=>e.lang!="en")
  bk([参考文献],("zh","ja","ko","ru").map(l=>other.filter(e=>e.lang==l)).flatten() + other.filter(e=>e.lang not in ("zh","ja","ko","ru")),manual:slots.at("bib_manual", default: none))
  if s("endnotes")!=[]{heading(numbering:none)[注释];s("endnotes")}
  if g("title_en")!="" or s("abstract-en")!=[]{
    pagebreak(weak:true)
    if g("title_en")!=""{mid(g("title_en"),f:latin-serif,z:14pt,w:"bold")}
    names(english:true)
    if s("abstract-en")!=[]{line([Abstract: ],s("abstract-en"),f:latin-serif)}
    if meta.keywords_en_list.len()>0{line([Keywords: ],meta.keywords_en_list.join("; "),f:latin-serif)}
  }
  if not meta.is_blind and s("biography")!=[]{line([作者简介：],s("biography"))}
}
