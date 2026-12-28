#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.captions
      v(4pt)
      p.body
    }else{
      p.body
      p.captions
    }
    if p.note!=none{p.note}
    p.footnotes
  })
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let units=affs.map(a=>a.name).filter(filled).dedup()
  let en-unit(u)=affs.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or en-unit(u)!=none)).dedup().map(u=>str(units.position(x=>x==u)+1))
    let shown=if filled(n) and not en and n.match(regex("^\\p{Han}{2}$"))!=none{n.clusters().join(" ")}else{n}
    if filled(n){[#shown#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("†")}]}
  }).filter(filled).join(if en{", "}else{"，"})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>{
    if en{[#if units.len()>1{super(str(i+1))}#en-unit(u).name_en]}
    else{[#u#if units.len()>1{super(str(i+1))}]}
  }).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,columns:1,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.2pt,spacing:3.2pt,justify:true)
  let line(c,size:12pt,font:zh-serif,bold:false,a:left,space:6pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind{
    if filled(field("funding")){notes.push([基金项目：#field("funding")])}
  }
  if notes.len()>0{
    footnote(numbering:_=>[],notes.join(linebreak()))
    counter(footnote).update(0)
  }
  line(meta.title,size:15pt,font:zh-strong,bold:true,a:center,space:12pt,sticky:true)
  line(names(),size:9pt,a:center,sticky:true)
  line(addresses(),size:9pt,a:center,sticky:true)
  if filled(slot("abstract")){line([#strong[摘　　要：]#slot("abstract")],size:9pt)}
  if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:14pt,a:center,bold:true,space:10pt,sticky:true)}
  line(names(en:true),font:latin-serif,size:9pt,a:center,sticky:true)
  line(addresses(en:true),font:latin-serif,size:9pt,a:center,sticky:true)
  if filled(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:9pt)}
  if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.map(k=>if k.len()>0{upper(k.at(0))+k.slice(1)}else{k}).join("；")],font:latin-serif,size:9pt)}
  let codes=()
  if filled(field("clc")){codes.push([中图分类号：#field("clc")])}
  if filled(field("document_code")){codes.push([文献标志码：#field("document_code")])}
  if filled(field("doi")){codes.push([DOI：#field("doi")])}
  if codes.len()>0{line(codes.join(h(2em)),size:9pt)}
  let hnum(..n)={
    let p=n.pos()
    if p.len()==3 {numbering("（1）",p.last())}
    else if p.len()>3 {numbering("①",p.last())}
    else{numbering("1.1",..p)}
  }
  set heading(numbering:hnum,supplement:[节])
  show heading.where(level:1,numbering:hnum):it=>{
    if it.body in ([引言],[前言]){counter(heading).update(0)}else{it}
  }
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:3):set text(font:zh-strong,weight:"bold")
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:center+top,inset:(x:3pt,top:3pt,bottom:6pt),stroke:.5pt)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if not meta.is_blind and filled(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
  if filled(slot("appendix")){{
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
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    heading(level:1)[参考文献]
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
  }
  if not meta.is_blind and filled(field("correspondence")){line([通信作者：#field("correspondence")],size:9pt)}
  if filled(field("revised")){line([修回日期：#field("revised")],size:9pt)}
}
