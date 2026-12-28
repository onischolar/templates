#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let present(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let sect(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgs=units.map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:25.4mm,right:25.4mm,top:27mm,bottom:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)

  let center-text(text-body,font:zh-serif,fs:12pt,after:10pt,weight:"regular",sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:false)
    align(center,text-body)
  })
  let intro-row(label,value,english:false,fs:10.5pt,indent:0pt)=block(width:100%,inset:(left:indent,right:indent),above:0pt,below:5.25pt,{
    set text(font:if english{latin-serif}else{zh-serif},size:fs)
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:true)
    text(font:if english{latin-serif}else{zh-strong},weight:"bold",label)
    value
  })
  let funded=not meta.is_blind and present(val("funding"))
  if present(val("section_name")){intro-row("",val("section_name"),fs:10.5pt)}
  center-text([#meta.title#if funded{super("*")}],font:zh-serif,fs:22pt,after:15pt,weight:"bold")
  if present(val("subtitle")){center-text([——#val("subtitle")],fs:14pt,after:10pt)}
  if people.len()>0{
    center-text(people.map(a=>a.name).join("　"),font:zh-serif,fs:14pt,after:15pt,sticky:false)
  }
  let front=present(sect("abstract")) or meta.keywords_list.len()>0 or present(val("clc")) or people.len()>0
  if front{
    line(length:100%,stroke:.55pt)
    v(6pt)
    let abstract-row(title,contents)=block(width:100%,above:0pt,below:5.25pt,{
      set text(font:zh-serif,size:11pt)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:true)
      text(font:zh-strong,weight:"bold",title)
      contents
    })
    if present(sect("abstract")){abstract-row("【摘　要】",sect("abstract"))}
    if meta.keywords_list.len()>0{abstract-row("【关 键 词】",meta.keywords_list.join("　"))}
    if present(val("clc")){abstract-row("【中图分类号】",val("clc"))}
    if not meta.is_blind {
      let infos=()
      for a in people{
        let us=a.at("affiliation_list",default:()).map(u=>u.name).filter(present).dedup()
        let mark=if a.at("corresponding",default:false){[（通信作者）]}else{[]}
        if us.len()>0{infos.push([#a.name#mark，#us.join("；")])}
      }
      if infos.len()>0{abstract-row("【作者信息】",infos.join("；"))}
      if present(val("author_bio")){abstract-row("【作者简介】",val("author_bio"))}
      if present(val("corresponding_info")){abstract-row("【通信作者】",val("corresponding_info"))}
      if present(val("contact_address")){abstract-row("【联系信息】",val("contact_address"))}
    }
    line(length:100%,stroke:.55pt)
    v(9pt)
  }
  if funded {
    place(bottom,float:true,clearance:7pt,block(width:100%,{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      line(length:30%,stroke:.5pt)
      [\* #val("funding")]
    }))
  }
  // The journal's printed issue restarts the circled note numbers on every page.
  
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:9pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0{
      let last=n.last()
      if n.len()==1{numbering("一、",last)}
      else if n.len()==2{[(#numbering("一",last))]}
      else if n.len()==3{[#last.]}
      else if n.len()==4{[(#last)]}
      else{numbering("①",last)}
    }
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures
  set math.equation(numbering:"(1)",number-align:end)
  if present(sect("body")){
    if present(sect("abstract")){pagebreak(weak:true)}
    sect("body")
  }
  if present(sect("appendix")){{
      let ap-content=sect("appendix")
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
        run.join()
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
  if not meta.is_blind and present(sect("acknowledgements")){heading(numbering:none)[致谢];sect("acknowledgements")}
  // Source citations are page notes; preserve manually supplied material but never add duplicate automatic entries.
  if present(sect("bib_manual")){heading(numbering:none)[参考文献];sect("bib_manual")}
  if present(val("title_en")){
    center-text(val("title_en"),font:latin-serif,fs:14pt,after:6pt)
  }
  if people.any(a=>present(a.at("name_en",default:""))){
    center-text(people.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(", "),font:latin-serif,fs:11pt,after:6pt,sticky:false)
  }
  if present(sect("abstract-en")){intro-row("Abstract: ",sect("abstract-en"),english:true)}
  if meta.keywords_en_list.len()>0{intro-row("Keywords: ",meta.keywords_en_list.join("; "),english:true)}
}
