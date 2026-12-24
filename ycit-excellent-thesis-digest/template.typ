#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let cw=(..latin-serif,..zh-serif)
  let ch=(..latin-serif,..zh-sans)
  let hs=g("discipline",default:"engineering")
  let digest=g("work_kind")=="design"
  let base=if g("compact",default:false){10.5pt}else{12pt}
  let tx(c,size:base,font:cw,weight:"regular")=text(c,size:size,font:font,weight:weight)
  let title(c)=align(center,tx(c,size:16pt,font:ch,weight:"bold"))
  let odd()=calc.rem(here().page(),2)==1
  set text(font:cw,size:base,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:18pt - base,spacing:18pt - base,justify:true)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:38mm,bottom:25mm,left:38mm,right:28mm),header-ascent:13mm,footer-descent:7.5mm,
    header:context{
      let line=if odd(){[盐城工学院本科生优秀毕业#if digest{[设计]}else{[论文]}选编]}else{meta.title}
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      align(center,tx(line,size:9pt))
    },
    footer:context align(if odd(){right}else{left},tx(counter(page).display("1"),size:9pt)))
  set heading(numbering:if hs=="engineering"{"1.1"}else{(a,..b)=>{
    let n=b.pos()
    if n.len()==0{numbering("一、",a)}
    else if n.len()==1{numbering("（一）",n.first())}
    else if n.len()==2{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  }})
  show heading:h=>context{
    let d=h.depth
    let sz=if d==1{14pt}else{12pt}
    let pre=if d==1{18pt}else if d<=3{9pt}else{6pt}
    let post=if d==1{18pt}else if d==2{9pt}else{6pt}
    let seq=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    set par(first-line-indent:0pt,leading:18pt - sz,spacing:18pt - sz,justify:false)
    block(sticky:true,width:100%,above:pre,below:post,align(if hs=="humanities-centered" and d==1{center}else{left},
      pad(left:if hs=="engineering" or (hs=="humanities-centered" and d==1){0pt}else{2em},
        tx(seq+h.body,size:sz,font:if d<=2{ch}else{cw},weight:if d==3{"bold"}else{"regular"}))))
  }
  {
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    v(18pt);align(center,tx(meta.title,size:22pt,font:ch,weight:"bold"));v(18pt)
    if not meta.is_blind{
      align(center,tx((g("major"),g("student_id"),names.join("、")).filter(x=>x!="").join("　"),size:12pt))
      if g("supervisor")!=""{align(center,tx(g("supervisor"),size:12pt))}
    }
  }
  if has("abstract"){
    title([摘要]);v(6pt);s("abstract")
    if meta.keywords_list.len()>0{parbreak();[#tx([关键词：],size:16pt,font:ch,weight:"bold")#meta.keywords_list.join("；")]}
  }
  if has("abstract-en"){
    title([Abstract]);v(6pt);s("abstract-en")
    if meta.keywords_en_list.len()>0{parbreak();[#tx([Keywords: ],size:16pt,font:ch,weight:"bold")#meta.keywords_en_list.join("; ")]}
  }
  show table.cell:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
  show figure.caption:set text(size:10.5pt,font:ch)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  s("body")
  if has("bibliography") and slots.at("bibliography",default:none) not in (none,[]){
    block(sticky:true,above:9pt,below:9pt,title([主要参考文献]));render-bib(s("bibliography"),size:10.5pt,leading:7.5pt,entry-spacing:7.5pt)
  }
  if has("appendix"){v(9pt);title([附录]);counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
}
