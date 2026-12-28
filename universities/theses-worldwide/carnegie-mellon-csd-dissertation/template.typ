#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k,d:"")=meta.at(k,default:d)
  let private(k)=if blind{""}else{g(k)}
  let paper=(paper:"us-letter",margin:(x:76.5pt,top:63pt,bottom:95pt),header:none)
  let leaf(c)=page(..paper,numbering:none,footer:none,c)
  let br()=pagebreak(weak:true)
  let has(k)=k in slots and slots.at(k)!=[]
  let ink=(..latin-serif,..zh-serif)
  let ctr(c,size:12pt,w:"regular")=align(center,text(c,size:size,weight:w))
  let lines(xs)=xs.map(x=>[#x]).join(linebreak())
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(c)=c.func()==heading and c.depth==1
  let seq=nodes(slots.body)
  set document(title:meta.title,author:names)
  set text(font:ink,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:17.6pt,all:true),leading:2.45pt,spacing:2.45pt,justify:true)
  if meta.title!="" or seq.any(root) or names.len()>0 or has("abstract") or meta.keywords_list.len()>0{
    leaf({
      set par(first-line-indent:0pt,leading:2.45pt,spacing:2.45pt,justify:false)
      v(117pt)
      ctr(meta.title,size:17.2pt,w:"bold")
      if names.len()>0{v(9pt);ctr(names.join(", "),size:14.3pt,w:"bold")}
      if private("technical_report")!=""{v(6pt);ctr(private("technical_report"))}
      if private("certification")!=""{v(4pt);ctr(private("certification"),size:14.3pt)}
      v(1fr)
      ctr(lines(("Computer Science Department","Kenneth C. Griffin School of Computer Science","Carnegie Mellon University","Pittsburgh, PA 15213")))
      v(.6fr)
      if private("committee")!=""{
        ctr([*Thesis Committee:*])
        ctr(lines(private("committee").split("\n").filter(v=>v!="")))
        v(12pt)
      }
      ctr(emph(lines(("Submitted in partial fulfillment of the requirements","for the degree of Doctor of Philosophy."))))
      v(1fr)
      let yr=private("copyright_year")
      if yr!="" and names.len()>0{ctr([Copyright © #yr #names.join(", ")],size:10.9pt)}
      if private("funding_note")!=""{
        v(8pt)
        set text(size:10pt)
        set par(leading:2pt,spacing:2pt,justify:false)
        for x in private("funding_note").split("\n").filter(v=>v!=""){par(x)}
      }
    })
  }
  if meta.keywords_list.len()>0{
    leaf({
      v(1fr)
      set par(first-line-indent:(amount:17.6pt,all:true))
      [*Keywords:* #meta.keywords_list.join(", ")]
    })
  }
  if not blind and has("dedication"){
    leaf({v(2.2in);align(center,emph(slots.dedication))})
  }
  let simple(t,c,abstract:false)=leaf({
    if abstract{v(74pt)}
    ctr(t,size:14.3pt,w:"bold");v(8pt)
    block(width:if abstract{400.4pt}else{100%},c)
  })
  if has("abstract"){simple([Abstract],slots.abstract,abstract:true)}
  if not blind and has("acknowledgements"){simple([Acknowledgements],slots.acknowledgements)}
  let frontnum=context align(center,text(numbering("i",here().page()),size:12pt))
  let pn=context align(center,text(counter(page).display("1"),size:12pt))
  let headline(c)={v(69pt);block(width:100%,above:0pt,below:34pt,text(c,size:24.8pt,weight:"bold"))}
  if seq.any(root){
    set page(..paper,numbering:none,footer:frontnum,footer-descent:27pt)
    headline([Contents])
    outline(title:none,depth:3,indent:auto)
    for (k,t,sel) in (("list_figures",[List of Figures],figure.where(kind:image)),("list_tables",[List of Tables],figure.where(kind:table))){
      if g(k,d:true){context if query(sel).any(x=>x.outlined){br();headline(t);outline(title:none,target:sel)}}
    }
  }
  set page(..paper,numbering:none,footer:pn,footer-descent:27pt)
  counter(page).update(1)
  set heading(numbering:"1.1")
  show heading:e=>context{
    let num=if e.numbering==none{[]}else{numbering(e.numbering,..counter(heading).at(e.location()))}
    if e.level==1{
      v(68pt)
      block(width:100%,sticky:true,above:0pt,below:41pt,{
        set text(size:24.8pt,weight:"bold")
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
        if num!=[]{block([Chapter #num]);v(20pt)}
        e.body
      })
    }else{
      let sz=(17.2pt,14.3pt,12pt).at(e.level - 2,default:12pt)
      block(sticky:true,above:17pt,below:11pt,text([#num#h(1.2em)#e.body],size:sz,weight:"bold"))
    }
  }
  set figure.caption(separator:[ #h(.4em)])
  show figure.caption:set text(size:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  let chapter=0
  for c in seq{
    if root(c){
      if chapter>0{br()}
      chapter+=1
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    let ch=calc.max(chapter,1)
    set figure(numbering:i=>numbering("1.1",ch,i))
    set math.equation(numbering:i=>[(#numbering("1.1",ch,i))])
    c
  }
  if has("appendix"){
    let app=nodes(slots.appendix)
    if app.any(root){
      let index=0
      let first=app.position(root)
      let prefix=app.slice(0,first)
      let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}else{[]}
      for c in app.slice(first){
        if root(c){
          index+=1
          br()
          if index==1{anchor}
          let title=heading([Appendix #numbering("A",index): #c.body],numbering:none)
          let label=c.at("label",default:none)
          if label==none{title}else{[#title#label]}
          counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
          counter(heading).update((index,0))
          if index==1{
            set figure(numbering:i=>numbering("A.1",index,i));set math.equation(numbering:i=>[(#numbering("A.1",index,i))]);prefix.join()
          }
        }else{
          let j=calc.max(index,1)
          set figure(numbering:i=>numbering("A.1",j,i));set math.equation(numbering:i=>[(#numbering("A.1",j,i))]);set heading(numbering:"A.1")
          c
        }
      }
    }else{br();heading([Appendix A],numbering:none);counter(figure.where(kind:image)).update(0);
counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);
set figure(numbering:i=>numbering("A.1",1,i));set math.equation(numbering:i=>[(#numbering("A.1",1,i))]);
slots.appendix}
  }
  if slots.bibliography not in (none,[]){br();heading([Bibliography],numbering:none);render-bib(slots.bibliography,size:12pt,leading:2.45pt,entry-spacing:6.45pt)}
}
