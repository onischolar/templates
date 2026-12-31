#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_part",default:"manuscript")
  let title=m("title")
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right,
    header:if mode in ("manuscript","complete") and has(m("running_title")){
      align(center,text(size:9pt,m("running_title")))
    }else{none})
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:11pt,all:true),leading:1.65pt,spacing:1.65pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set text(size:11pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  let field(label,v,always:false)=if always or has(v){
    block(width:100%,above:9pt,below:5pt,sticky:true,strong(label))
    if has(v){v;parbreak()}
  }
  let title-lines()={
    set par(justify:false,first-line-indent:0pt)
    if has(title){block(width:100%,sticky:true,align(center,text(size:14pt,weight:"bold",title)))}
    if has(m("subtitle")){block(width:100%,sticky:true,align(center,m("subtitle")))}
    if has(m("running_title")){block(width:100%,[Running title: #m("running_title")])}
  }
  let authors()={
    set par(justify:false,first-line-indent:0pt)
    if people.len()>0{
      block(width:100%,sticky:true,align(center,people.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join(", ")))
      for a in people{
        let af=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if af.len()>0{block(width:100%,align(center,af.join("; ")))}
        if has(a.at("email",default:"")){block(width:100%,align(center,[#a.name, e-mail: #a.email]))}
        if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.orcid]))}
      }
    }
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    if has(s("abstract")){
      block(width:100%,above:9pt,below:6pt,[*Abstract:* #s("abstract")])
    }
    let ks=m("keywords_list",default:())
    if ks.len()>0{block(width:100%,above:6pt,below:6pt,[*Keywords:* #ks.join(", ")])}
  }
  let appendix()={
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,sticky:true,[Appendix #counter(heading).display("A") #h.body])
      }
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    }
  }
  let source()={s("body");s("figures");s("tables");appendix()}
  let capture(doc)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<agg-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<agg-art>])
    show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
    show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<agg-source-note>])}
    pdf.artifact(doc)
  }
  show footnote.entry:e=>context if mode not in ("tables","figures") or not query(<agg-source-note>).any(x=>x.value==e.note.location()){e}
  let replay(kind)=context{
    for (i,item) in query(<agg-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:kind==table,[#strong(item.num). #item.title])}else{none}
      if kind==table{cap;item.body}else{v(6pt);align(center,item.body);cap}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,item.note)}
      if has(item.footnotes){item.footnotes}
    }
  }
  if mode in ("figures","tables"){
    set footnote.entry(separator:none)
    title-lines()
    replay(if mode=="figures"{image}else{table})
    capture({abstracts();source()})
  }else{
    title-lines()
    authors()
    abstracts()
    s("body")
    s("figures")
    s("tables")
    appendix()
    field([Use of generative AI],s("ai-declaration"))
    if not blind{
      field([Acknowledgements],{
        s("acknowledgements")
        if has(s("acknowledgements")) and has(s("funding")){parbreak()}
        if has(s("funding")){s("funding")}else if m("no_funding",default:false){[No external funding was received.]}
      },always:true)
      field([Author contributions],s("author-contributions"),always:true)
    }
    field([Data availability statement],if blind{s("data-availability-blind")}else{s("data-availability")},always:true)
    let conflict=if blind{s("competing-interests-blind")}else{s("competing-interests")}
    field([Competing interests],if has(conflict){conflict}else if m("no_conflict",default:false){[The authors declare no competing interests.]})
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,[References])
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt,hanging-indent:6mm)}
      else{s("bib_manual")}
    }
  }
}
