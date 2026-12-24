#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind {()}else {meta.authors.map(x=>x.name)}
  let v0(k)=if blind {""}else {meta.at(k,default:"")}
  let get(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let br()=pagebreak(weak:true)
  let hfont=zh-strong
  let serif=latin-serif+zh-serif
  let show-at(s,k,c,font:hfont)=align(center,text(font:font,size:s,tracking:k,top-edge:s,bottom-edge:0pt,c))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt),header:none,footer:none)
  {
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    v(139.4pt)
    show-at(42pt,5pt,[沈阳科技学院],font:zh-kai)
    v(20.65pt)
    show-at(26pt,5pt,[本科生毕业设计（论文）工作])
    v(14.85pt)
    show-at(26pt,5pt,[手册])
    let title-label=[#text([题])#h(32pt)目：]
    let vals=((title-label,meta.title),([专#h(32pt)业：],v0("major")),([班#h(32pt)级：],v0("student_class")),
         ([学生姓名：],names.join("、")),([指导教师：],v0("supervisor")))
    let items=grid(columns:(96pt,216pt),row-gutter:10.65pt,align:(top+left,top+center),
      ..vals.map(p=>(
        text(font:hfont,size:16pt,top-edge:16pt,bottom-edge:0pt,p.first()),
        if has(p.last()) {
          block(width:100%,stroke:(bottom:.5pt),above:0pt,below:0pt,inset:(bottom:1pt),
            text(font:serif,size:16pt,top-edge:16pt,bottom-edge:0pt,p.last()))
        }else {block(width:100%,height:17pt,stroke:(bottom:.5pt),above:0pt,below:0pt)}
      )).flatten())
    context {
      let extra=calc.max(0pt,measure(items).height - 135pt)
      v(calc.max(22pt,164.85pt - extra))
      pad(left:51.45pt,items)
    }
  }
  if ("body","abstract","abstract-en","appendix").any(k=>has(get(k))) or slots.at("bib_entries",default:()).len()>0 {
    br()
    set page(margin: (left:90pt,right:90pt,top:72pt,bottom:72pt), numbering:none)
    set text(font:serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
    set par(leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true),justify:true)
    if has(get("abstract")) {heading(numbering:none,[摘要]);get("abstract")}
    if has(get("abstract-en")) {heading(numbering:none,[Abstract]);get("abstract-en")}
    if has(get("body")) {get("body")}
    let bib=slots.at("bib_entries",default:())
    if slots.bibliography not in (none,[],[ ]) {heading(numbering:none,[参考文献]);slots.at("bib_manual", default: none);oni-bib-default(entries:bib)}
    if has(get("appendix")) {get("appendix")}
    if not blind and has(get("acknowledgements")) {get("acknowledgements")}
  }
}
