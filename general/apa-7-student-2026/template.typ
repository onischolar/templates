#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let title=meta.title
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let legacy=if named{m("author")}else{""}
  let affs(a)=a.at("affiliation_list",default:()).map(u=>{
    let n=u.at("name",default:"")
    let other=authors.map(a=>a.at("affiliation_list",default:())).flatten().find(v=>v.at("name",default:"")==n and v.at("name_en",default:"") not in ("",none))
    if other==none{n}else{other.name_en}
  }).filter(x=>x not in ("",none)).dedup()
  let affiliations=authors.map(affs).flatten().dedup()
  let names=if authors.len()>0{authors.map(a=>a.name)}else if legacy!=""{(legacy,)}else{()}
  set document(title:title,author:names)
  set page(paper:"us-letter",margin:1in,header-ascent:.5in,header:context align(right,counter(page).display()))
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  set math.equation(numbering:"(1)")
  show ref: it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}
    else if it.element!=none and it.element.func()==figure and it.element.supplement==[Appendix]{
      let e=it.element
      let tag=numbering(e.numbering,..counter(figure.where(kind:e.kind)).at(e.location()))
      link(it.target,if tag in ([],[ ]){[Appendix]}else{[Appendix #tag]})
    }else{it}
  }
  show heading.where(level:1):set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show quote.where(block:true):it=>block(inset:(left:.5in),above:15.6pt,below:15.6pt,{set par(first-line-indent:(amount:.5in,all:false));it.body;if it.attribution!=none{[ — #it.attribution]}})
  show figure:set align(left)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>context if it.kind in (table,image){
    block(width:100%,sticky:true,{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      align(left,[#strong[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering)]}]#linebreak()#emph(it.body)])
    })
  }else{it}
  let title-content=align(center,{
    set par(first-line-indent:0pt,spacing:15.6pt,leading:15.6pt)
    strong(title)
    if named{
      v(24pt)
      if authors.len()>0{
        authors.map(a=>if affiliations.len()>1 and affs(a).len()>0{[#a.name#super(affs(a).map(s=>str(affiliations.position(x=>x==s)+1)).join(","))]}else{a.name}).join([, ],last:if authors.len()>2{[, and ]}else{[ and ]})
      }else if legacy!=""{legacy}
      if affiliations.len()>0{
        for (i,a) in affiliations.enumerate(){parbreak();if affiliations.len()>1{super(str(i+1))};a}
      }else if m("affiliation")!=""{parbreak();m("affiliation")}
      for t in (m("course"),m("instructor"),m("date")).filter(x=>x!=""){parbreak();t}
    }else if m("date")!=""{parbreak();m("date")}
  })
  context v(calc.max(0pt,calc.min(72pt,648pt - measure(title-content,width:468pt).height)))
  title-content
  pagebreak(weak:true)
  let abstract=slots.at("abstract",default:m("abstract"))
  if abstract not in ("",none,[],[ ]){
    align(center,strong[Abstract])
    {set par(first-line-indent:0pt);abstract}
    let keys=meta.at("keywords_list",default:())
    if keys.len()>0{[#emph[Keywords:] #keys.join(", ")]}else if m("keywords") not in ("",none,()){[#emph[Keywords:] #m("keywords")]}
    pagebreak(weak:true)
  }
  align(center,strong(title))
  oni-run-in-headings(slots.at("body",default:[]))
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    pagebreak(weak:true)
    heading[References]
    render-bib(slots.bibliography,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
  }
  if slots.at("appendix",default:none) not in (none,[],[ ]){
    let material=slots.appendix
    let pieces=if material.func()==[].func(){material.children}else{(material,)}
    let breaks=range(pieces.len()).filter(k=>pieces.at(k).func()==heading and pieces.at(k).at("depth",default:1)==1)
    let prefix=if breaks.len()>0{pieces.slice(0,breaks.first())}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    let lead=if anchored{prefix.slice(0,-1)}else{prefix}
    let n=calc.max(1,breaks.len())
    for i in range(n){
      pagebreak(weak:true)
      if i==0 and anchored{anchor}
      let letter=numbering("A",i+1)
      let payload=if breaks.len()>0{pieces.slice(breaks.at(i)+1,breaks.at(i+1,default:pieces.len()))}else{pieces}
      let combined=if i==0{lead+payload}else{payload}
      let visible=combined.filter(x=>x not in ([],[ ]) and x.func()!=parbreak and x.func()!=(context {}).func())
      let lone=visible.len()==1 and (
        (visible.first().func()==figure and visible.first().kind in (image,table))
        or repr(visible.first()).starts-with("styled(child: context()")
      )
      rehead(if breaks.len()>0{pieces.at(breaks.at(i))}else{none},[Appendix#if n>1{[ #letter]}])
      if breaks.len()>0{align(center,strong(pieces.at(breaks.at(i)).body))}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:x=>[#letter#x])
        set math.equation(numbering:x=>[(#letter#x)])
        if lone{
          set figure(supplement:[Appendix],numbering:x=>if n>1{letter}else{[]})
          show figure.caption: cap=>if breaks.len()==0{align(center,strong(cap.body))}else{[]}
          oni-run-in-headings(combined.join())
        }else{oni-run-in-headings(combined.join())}
      }
    }
  }
}
