#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "chicago-notes-bibliography")
 show: oni-academic-defaults
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let present(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let slot(k)=slots.at(k,default:[])
 let field(label,v,zh-label:false)=if present(v){par([#if zh-label{text(font:zh-strong,weight:"bold",label)}else{strong(label)}#v])}
 let H(x)=block(width:100%,sticky:true,above:8pt,below:5pt,text(font:zh-serif,size:11pt,weight:"bold",x))
 let targets=slots.bib_entries.map(e=>e.target).filter(present).map(label)
 set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:counter(footnote).update(0),footer:none,numbering:none)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:7.44pt,spacing:7.44pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
 show link:l=>if not other-style and (l.dest in targets) {l.body}else{l}
 show quote.where(block:true):q=>block(width:100%,inset:(left:2em),text(font:zh-kai,q.body))
 set heading(numbering:(..p)=>{
  let a=p.pos(); let n=a.last()
  numbering(("一、","（一）","1.","（1）").at(calc.min(a.len()-1,3)),n)
 })
 show heading:it=>block(sticky:true,above:if it.level==1{10pt}else{6pt},below:4pt,
  text(font:zh-sans,size:if it.level==1{11pt}else{10.5pt},weight:"bold",it))
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.5em)])
 show figure.caption:set align(center)
 show figure.caption.where(position:top):it=>block(sticky:true,it)
 show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(size:10.5pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let full-title(t,sz:20pt,face:zh-serif)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:9pt,t))
 }
 full-title(meta.title)
 if present(f("subtitle")){full-title([——#f("subtitle")],sz:13pt)}
 if named and a.len()>0{
  let note=if a.len()>0 or present(f("funding")) or present(slot("acknowledgements")){
   let bios=a.map(x=>[ #x.name #if x.affiliation_list.len()>0{[, #x.affiliation_list.map(y=>y.name).dedup().join("、")]} ]).join("；")
   [
    #field("作者简介：",if present(f("bio")){f("bio")}else{bios})
    #field("基金项目：",f("funding"))
    #field("致谢：",slot("acknowledgements"))
   ]
  }
  align(center,block(width:100%,above:6pt,below:6pt,[#text(font:zh-kai,size:13pt,a.map(a=>a.name).join("　"))#if note!=none{footnote(numbering:n=>[ #h(0pt)],note)}]))
  if note!=none{counter(footnote).update(0)}
 }
 {
  set par(leading:7.44pt,spacing:7.44pt,first-line-indent:0pt)
  set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true))
  field("摘 要：",slot("abstract"),zh-label:true)
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"),zh-label:true)}
 }
 slots.body
 if present(slot("appendix")){{
      let ap-content=slot("appendix")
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
  let manual-bib=slots.at("bib_manual",default:none)
  if other-style and (manual-bib not in (none,[],[ ],"") or slots.bib_entries.len()>0) {
    parbreak()
    slots.at("bibliography",default:none)
  } else if not other-style and manual-bib not in (none,[],[ ],"") {
    let lang=meta.at("lang",default:"zh-CN")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant"){[本刊採隨文註釋，不列文末參考文獻表。手錄書目仍保留於原稿，請將相關條目移入相應註釋。]}
      else if meta.at("lang_code",default:"zh")=="zh"{[本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。]}
      else{[This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.]}
    block(width:100%,above:5pt,below:5pt,text(notice))
  }
 {
  set text(font:latin-serif,lang:"en")
  set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
  if present(f("title_en")){v(8pt);full-title(f("title_en"),sz:13pt,face:latin-serif)}
  field("Abstract: ",slot("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
}
