#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind
  let aa=if blind {()} else {meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:none,header:none,footer:none)
  set text(font:(..latin-serif,..zh-serif),lang:"zh",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:7pt,spacing:7pt,first-line-indent:(amount:2em,all:true))
  show regex("[!-~]{50,}"): s=>s.text.clusters().chunks(11).map(x=>x.join("")).join(sym.zws)
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1 {numbering("一、",n.first())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("(1)",n.last())}
  })
  show heading: set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading: set block(above:11pt,below:8pt,sticky:true)
  show heading.where(level:1): set text(font:zh-sans,size:13pt,weight:"bold")
  show heading.where(level:2): set text(font:zh-sans,size:11pt,weight:"bold")
  show heading: f=>context {
    let nums=counter(heading).at(f.location())
    let b=if f.numbering==none {f.body} else {[#numbering(f.numbering,..nums)#h(.28em)#f.body]}
    let level=f.level
    if level < 4 {
      block(above:11pt,below:8pt,sticky:true,width:100%,
        align(if level==1 {center} else {left},[ #if level>1 {h(1em)}#strong(b) ]))
    }
  }
  let prose-headings(b)={
    let xs=b.at("children",default:(b,))
    for (i,c) in xs.enumerate() {
      let pre=xs.at(i - 1,default:[]); let prev=if i>1 and pre==[ ] {xs.at(i - 2)} else {pre}
      let next=xs.at(i + 1,default:[])
      let following=xs.at(i + 2,default:[])
      if c.func()==heading and c.depth>=4 {
        box(width:0pt,height:0pt,c)
        context {
          let n=counter(heading).get().last()
          [#h(-1em)#strong([#numbering("(1)",n)#h(.35em)#c.body])#h(.6em)]
        }
      } else if i>0 and c.func()==parbreak and prev.func()==heading and prev.depth>=4 and next.func()!=heading and following.func()!=heading {none} else {c}
    }
  }
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption: set align(center)
  set figure.caption(separator:h(2em))
  show figure.caption: set text(size:10pt)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:4pt)
  set table(inset:(x:4pt,y:4pt),stroke:1pt)
  let circle-marker(n)=if n<=20 {str.from-unicode(0x2460 + n - 1)}
    else if n<=35 {str.from-unicode(0x3251 + n - 21)}
    else if n<=50 {str.from-unicode(0x32b1 + n - 36)}
    else {box(baseline:35%,circle(stroke:.45pt,inset:.8pt,text(size:6pt,str(n))))}
  let notes = <mw-endnote>
  let ctr=counter("mw-endnote")
  let marker(f)=context {
      ctr.step()
      context {
        let n=ctr.get().first()
        let tag=label("mw-note-"+str(n))
        let here=label("mw-note-mark-"+str(n))
        [#metadata((number:n,body:f.body))#notes#metadata(n)#here#link(tag,super(circle-marker(n)))]
      }
  }
  show footnote: marker
  show footnote.entry: _=>[]
  set footnote.entry(separator:[])
  let no-indent(body)={set par(first-line-indent:0pt,leading:5pt,spacing:6pt);body}
  let field(k)=meta.at(k,default:"")
  let en=field("title_en")
  no-indent(align(center,block(above:1pt,below:9pt,sticky:true,text(size:20pt,weight:"bold",meta.title))))
  if en!="" {no-indent(align(center,block(below:8pt,sticky:true,text(font:latin-serif,size:14pt,weight:"bold",en))))}
  if not blind and aa.len()>0 {
    let phones=field("author_phones").split("\n")
    let author-list=aa.enumerate().map(((i,a))=>{
      let aff=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="").dedup().join("；");let mail=a.at("email",default:"");let phone=phones.at(i,default:"")
      [#a.name#if aff not in ("",none) {[（#aff）]}#if phone!="" and phone!=none {[　#phone]}#if mail!="" and mail!=none {[　#mail]}]
    })
    no-indent(align(center,block(below:8pt,text(size:10.5pt,author-list.join([；])))))
    if field("mailing_address")!="" {
      for address in field("mailing_address").split("\n") {
        no-indent(block(text(size:10pt,[*邮寄地址：*#address])))
      }
    }
  }
  if "abstract" in slots {no-indent(block([*摘要：*#slots.abstract]))}
  if meta.keywords_list.len()>0 {no-indent(block([*关键词：*#meta.keywords_list.join("；")]))}
  if not blind and "acknowledgements" in slots {no-indent(block(text(size:10pt,[*致谢：*#slots.acknowledgements])))}
  if "abstract-en" in slots {
    no-indent(block(text(font:latin-serif,lang:"en",size:10pt,[*Abstract.* #slots.at("abstract-en")])))
  }
  if meta.keywords_en_list.len()>0 {
    no-indent(block(text(font:latin-serif,lang:"en",size:10pt,[*Keywords:* #meta.keywords_en_list.join("; ")])))
  }
  if field("clc")!="" or field("document_code")!="" {
    no-indent(block([#if field("clc")!="" {[*中图分类号：*#field("clc")]}#if field("document_code")!="" {[　*文献标识码：*#field("document_code")]}]))
  }
  if not blind {
    if field("funding")!="" {no-indent(block(text(size:10pt,[*基金资助：*#field("funding")])) )}
    let ca=aa.filter(a=>a.at("corresponding",default:false)).map(a=>a.name)
    if ca.len()>0 {no-indent(block(text(size:10pt,[*通讯作者：*#ca.join("、")])) )}
  }
  v(7pt)
  prose-headings(slots.body)
  context {
    let endnotes=query(notes).map(n=>n.value)
    if endnotes.len()>0 {
      heading(numbering:none)[注释]
      for note in endnotes {
        let tag=label("mw-note-"+str(note.number));let here=label("mw-note-mark-"+str(note.number))
        no-indent(block(width:100%,text(size:10pt,[#link(here,circle-marker(note.number))#note.body #tag])))
      }
    }
  }
  if slots.bibliography not in (none,[]) {
    heading(numbering:none)[参考文献]
    set par(first-line-indent:0pt)
    render-bib(slots.bibliography,size:10pt,leading:5pt,entry-spacing:5pt)
  }
  if "appendix" in slots {
    heading(numbering:none)[附录]
    counter(heading).update(0)
    set heading(numbering:"A.1")
    slots.appendix
  }
}
