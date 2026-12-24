#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let width=504pt
  let gutter=18pt
  let height=648pt
  let setup=(paper:"us-letter",margin:(x:54pt,y:72pt),header:none,footer:none,numbering:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..setup,columns:2)
  set columns(gutter:gutter)
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:.8em,bottom-edge:-.2em,hyphenate:true)
  set par(justify:true,leading:1.2pt,spacing:1.2pt,first-line-indent:(amount:15pt,all:true))
  let nums(..a)=numbering("1.1.",..a.pos())
  set heading(numbering:nums)
  let caps(c)=c
  show heading:x=>context{
    let text-block=if x.numbering==none{x.body}
      else{[#nums(..counter(heading).at(x.location())) #x.body]}
    if x.level<=2{
      block(width:100%,sticky:true,above:9pt,below:8pt,{
        set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
        text(size:if x.level==1{12pt}else{11pt},weight:"bold",text-block)
      })
    }else{
      [#text(text-block,weight:"bold",style:if x.level>=4{"italic"}else{"normal"}). ]
    }
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  let run(c)={
    let skip=false
    for x in nodes(c){
      let run-in=x.func()==heading and (x.depth==3 or x.depth==4)
      if run-in{parbreak();x;skip=true}
      else if skip and (x.func()==parbreak or x.func()==linebreak){none}
      else{x;skip=false}
    }
  }
  set math.equation(numbering:"(1)",number-align:end)
  set figure.caption(separator:h(.45em))
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption.where(position:top):it=>context align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:2pt)
    [#it.supplement #it.counter.display(it.numbering)]
    linebreak()
    caps(it.body)
  }))
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:2pt,y:2pt),stroke:(_,y)=>(top:if y==0{.9pt}else{none},bottom:if y==0{.5pt}else{none}))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt)
  show link:l=>{
    show regex("\\S{30,}"):x=>x.text.clusters().chunks(8).map(s=>s.join()).join(sym.zws)
    l
  }
  let author-block(a)=align(center,block({
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
    text(size:11pt,a.name)
    for key in ("department","affiliation","location","email","orcid"){
      let v=a.at(key,default:"")
      if v!=""{
        linebreak()
        if key=="department" or key=="affiliation"{emph(v)}
        else if key=="email"{link("mailto:"+v,v)}
        else{v}
      }
    }
  }))
  let front={
    v(21.5pt)
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(center,block(below:20pt,text(size:14pt,weight:"bold",meta.title)))
    if authors.len()>0{
      let limit=calc.min(3,authors.len())
      for group in authors.chunks(limit){
        let layout-cols=group.map(_=>1fr)
        grid(columns:layout-cols,column-gutter:8pt,row-gutter:5pt,..group.map(author-block))
        v(3pt)
      }
    }
  }
  context{
    let measured=measure(front,width:width).height
    if measured>height - 36pt{
      set page(..setup,columns:1)
      front
    }else{
      place(top+left,scope:"parent",float:true,clearance:12pt,block(width:100%,front))
    }
  }
  let fund=if blind{""}else{meta.at("funding",default:"")}
  if fund!=""{footnote(numbering:n=>none,fund);counter(footnote).update(0)}
  let abstracts=("abstract","abstract-en").map(k=>slots.at(k,default:none)).filter(x=>x!=none and x!=[])
  if abstracts.len()>0{
    block({set text(size:9pt,weight:"bold");set par(first-line-indent:0pt,leading:2pt)
      [#emph[Abstract]—#abstracts.join(parbreak())]})
  }
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  if terms.len()>0{block({set text(size:9pt,weight:"bold");set par(first-line-indent:0pt)
    [#emph[Index Terms]—#terms.join(", ")]})}
  run(slots.body)
  if "ethics-considerations" in slots{heading(numbering:none)[Ethics Considerations];slots.at("ethics-considerations")}
  if not blind and "competing-interests" in slots{heading(numbering:none)[Competing Interests];slots.at("competing-interests")}
  if not blind and "acknowledgements" in slots{heading(numbering:none)[Acknowledgment];slots.acknowledgements}
  if slots.bibliography!=none{heading(numbering:none)[References];render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:1.2pt)}
  if "appendix" in slots and slots.appendix!=[]{
    let appendix={heading(numbering:none)[Appendix];run(slots.appendix)}
    context if measure(appendix,width:(width - gutter)/2).height < height/3{block(breakable:false,appendix)}else{appendix}
  }
}
