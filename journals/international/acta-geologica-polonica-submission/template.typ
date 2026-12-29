#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:19pt,below:15.6pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:19pt,below:15.6pt,sticky:true,upper(h.body))
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[Text-fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set table(align:left+top,inset:5pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  let field(label,v)=if has(v){block(width:100%,sticky:true,strong(label));v;parbreak()}
  let title-page()={
    if has(title){block(width:100%,sticky:true,strong(title))}
    if has(m("subtitle")){block(width:100%,sticky:true,m("subtitle"))}
    if people.len()>0{
      block(width:100%,sticky:true,people.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join(", "))
      for a in people{
        let af=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if af.len()>0{block(width:100%,af.join("; "))}
        if has(a.at("email",default:"")){block(width:100%,[#a.name: #a.email])}
        if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
      }
    }
    if not blind and has(m("correspondence_address")){block(width:100%,m("correspondence_address"))}
  }
  let abstracts()={
    field([Abstract],s("abstract"))
    let ks=m("keywords_list",default:())
    if ks.len()>0{block(width:100%,[#strong[Key words:] #ks.join(", ")])}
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
  let plate-block()={
    if has(s("plates")){
      counter(figure.where(kind:image)).update(0)
      show figure.where(kind:image):set figure(supplement:[Pl.],numbering:"1")
      s("plates")
    }
  }
  let capture(doc,source-only:false,plate:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:if plate{"plate"}else{"image"},num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<agp-art>])
      if not source-only{block(width:100%,[\[#f.supplement #n is included in the separate #if plate{[Plates]}else{[Text figures]} export.\]])}
    }
    if source-only{
      show figure.where(kind:table):none
      show table:none
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<agp-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if mode not in ("figures","plates") or not query(<agp-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legends:false)=context{
    for (i,item) in query(<agp-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if not legends{v(6pt);align(center,item.body)}
      if has(item.num) or has(item.title){block(width:100%,above:12pt,below:6pt,[#strong(item.num). #item.title])}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,item.note)}
      if has(item.footnotes){item.footnotes}
    }
  }
  let source()={s("body");s("tables");s("figures");appendix()}
  if mode in ("figures","plates"){
    set footnote.entry(separator:none)
    title-page()
    replay(if mode=="plates"{"plate"}else{"image"})
    capture({abstracts();source()},source-only:true)
    capture(plate-block(),source-only:true,plate:true)
  }else{
    title-page()
    if mode=="complete"{abstracts()}else{capture(abstracts())}
    if has(s("body")){pagebreak(weak:true)}
    if mode=="complete"{s("body");s("tables");s("figures");appendix()}
    else{capture(source())}
    field([Repositories of specimens],s("repositories"))
    if not blind{field([Acknowledgements],s("acknowledgements"))}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,[References])
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:6mm)}
      else{s("bib_manual")}
    }
    if mode=="complete"{plate-block()}
    else{
      capture(plate-block(),plate:true)
      context if query(<agp-art>).any(v=>v.value.kind=="image"){
        heading(numbering:none,[Text-figure captions])
        replay("image",legends:true)
      }
      context if query(<agp-art>).any(v=>v.value.kind=="plate"){
        heading(numbering:none,[Plate captions])
        replay("plate",legends:true)
      }
    }
  }
}
