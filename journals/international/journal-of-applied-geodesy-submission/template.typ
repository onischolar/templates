#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_part",default:"manuscript")
  let title=m("title")
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:(..n)=>if n.pos().len()<=4{numbering("1.1",..n.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:6pt,spacing:6pt)
  show table.cell:set footnote(numbering:"a")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  let field(label,v)=if has(v){block(width:100%,sticky:true,strong(label));v;parbreak()}
  let declared(k,flag,default)=if has(s(k)){s(k)}else if m(flag,default:false){default}else{none}
  let contribution()={
    if m("confirm_authorship",default:false){
      if people.len()==1{[The author has accepted responsibility for the entire content of this manuscript and approved its submission.]}
      else{[All authors have accepted responsibility for the entire content of this manuscript and approved its submission.]}
      if has(s("author-contributions")){parbreak()}
    }
    s("author-contributions")
  }
  let statements=(
    ("Research ethics",declared("research-ethics","ethics_not_applicable",[Not applicable.])),
    ("Informed consent",declared("informed-consent","consent_not_applicable",[Not applicable.])),
    ("Author contributions",if not blind{contribution()}else{none}),
    ("Use of AI or machine learning tools",declared("ai-declaration","no_ai",[None declared.])),
    ("Competing interests",declared("competing-interests","no_conflict",[The authors state no conflict of interest.])),
    ("Research funding",declared("funding","no_funding",[None declared.])),
    ("Data availability",declared("data-availability","no_raw_data",[Not applicable.])),
  )
  let title-page()={
    if has(title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",title))}
    if has(m("subtitle")){block(width:100%,sticky:true,m("subtitle"))}
    if has(m("running_title")){field([Running title],m("running_title"))}
    if people.len()>0{
      block(width:100%,sticky:true,people.map(a=>[ #a.name#if a.at("corresponding",default:false){super("*")}]).join(", "))
      for a in people{
        let af=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if af.len()>0 or has(a.at("email",default:"")){
          block(width:100%,[#a.name: #af.join("; ") #a.at("email",default:"")])
        }
      }
      if has(m("correspondence_address")){field([Correspondence],m("correspondence_address"))}
    }
    if not blind{field([Author contributions],contribution())}
  }
  let abstracts()={
    if has(s("abstract")){
      heading(numbering:none,[Abstract])
      if mode=="complete"{s("abstract")}else{
        show figure:f=>[\[This illustration is not permitted in the abstract. It is visible in the Complete copy.\]]
        show table:t=>pdf.artifact([\[This table is not permitted in the abstract. It is visible in the Complete copy.\]])
        show footnote:f=>[\[This footnote is not permitted in the abstract. It is visible in the Complete copy.\]]
        show math.equation:e=>[\[This equation is not permitted in the abstract. It is visible in the Complete copy.\]]
        s("abstract")
      }
    }
    let ks=m("keywords_list",default:())
    if ks.len()>0{block(width:100%,[#strong([Keywords:]) #ks.join("; ")])}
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
  let capture(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jag-art>])
      if not source-only{
        block(width:100%,if f.kind==table{[\[Place #f.supplement #n near here\]]}else{[\[Place #f.supplement #n near here — see the separately uploaded figure\]]})
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<jag-art>#if not source-only{block(width:100%,[\[Place the following table near here — see tables after References\]])}])
    }
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jag-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if mode not in ("tables","figures") or not query(<jag-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legends:false)=context{
    for (i,item) in query(<jag-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:8pt,below:6pt,sticky:kind==table,[#strong(item.num). #item.title])}else{none}
      if kind==table{cap;item.body}
      else if legends{cap}
      else{align(center,item.body);cap}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,item.note)}
      if has(item.footnotes){item.footnotes}
    }
  }
  let source()={s("body");s("figures");s("tables");appendix()}
  if mode=="declarations"{
    heading(numbering:none,[Template for Ethical and Legal Declarations])
    if has(title){title}
    let rows=if not blind and has(s("acknowledgements")){([Acknowledgments],s("acknowledgements"))}else{()}
    rows+=statements.flatten().map(x=>if x==none{[]}else{x})
    table(columns:(36%,1fr),table.header([*STATEMENT*],[*TEXT*]),..rows)
    if not blind{field([Other declarations],s("other-declarations"))}
  }
  else if mode=="supplement"{
    if has(title){title}
    heading(numbering:none,[Supplementary material])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }
  else if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    if has(title){title}
    replay(if mode=="tables"{table}else{image})
    capture({s("abstract");source()},source-only:true)
  }
  else{
    title-page()
    abstracts()
    if mode=="complete"{s("body");s("figures");s("tables")}else{capture({s("body");s("figures");s("tables")})}
    if has(s("abbreviations")){field([Abbreviations],s("abbreviations"))}
    if mode=="complete"{appendix()}else{capture(appendix())}
    if not blind{field([Acknowledgments],s("acknowledgements"))}
    for (label,v) in statements{
      if label!="Author contributions"{
        block(width:100%,sticky:true,strong(label))
        if has(v){v;parbreak()}
      }
    }
    if not blind{field([Other declarations],s("other-declarations"))}
    if has(s("bib_manual")) or has(s("bibliography")){
      heading(numbering:none,[References])
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:6mm)}
      else{s("bib_manual")}
    }
    if mode=="manuscript"{
      replay(table)
      replay(image,legends:true)
      if has(s("supplementary")){block(width:100%,[Supplementary material is available in the separate Supplementary material export.])}
    }else if has(s("supplementary")){
      heading(numbering:none,[Supplementary material])
      s("supplementary")
    }
  }
}
