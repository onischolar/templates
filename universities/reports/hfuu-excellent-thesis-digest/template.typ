#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let g(k)=meta.at(k,default:"")
  let ns=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let sf=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  set document(title:meta.title,author:ns)
  set page(paper:"a4",margin:(x:31.8mm,y:25.4mm),
    background:place(left+top,dx:143.2mm,dy:10mm,image("official-watermark.png",width:36.8mm)),
    header:align(center,block(width:100%,{
      text([合肥大学毕业设计（论文）],size:9pt,font:sf);v(4pt);line(length:100%,stroke:.6pt)
    })),header-ascent:2mm,
    footer:context align(center,text([第 #counter(page).display("1") 页],size:9pt,font:sf)),footer-descent:7mm)
  set text(font:sf,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
  {
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    v(52pt);align(center,text(meta.title,font:hf,size:16pt,weight:"bold"));v(16pt)
    if not meta.is_blind and ns.len()>0{align(center,text([#g("college_major")　#ns.join("、")],size:12pt));v(10pt)}
    if not meta.is_blind and g("supervisor")!=""{align(center,text([指导教师：#g("supervisor")],size:12pt));v(11pt)}
    set text(size:9pt)
    set par(leading:11pt,spacing:11pt,justify:true)
    if has("abstract"){[#[*摘要：*]#s("abstract")];parbreak()}
    if meta.keywords_list.len()>0{[*关键词：*#meta.keywords_list.join("；")];parbreak()}
    if has("abstract-en"){[*Abstract:* #s("abstract-en")];parbreak()}
    if meta.keywords_en_list.len()>0{[*Keywords:* #meta.keywords_en_list.join("; ")]}
  }
  set heading(numbering:"1.1")
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    block(sticky:true,above:10pt,below:6pt,text(n+h.body,font:if h.depth<=2{hf}else{sf},size:if h.depth==1{12pt}else{10.5pt},weight:"bold"))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.caption:set text(size:9pt)
  if has("introduction"){let slot-nodes=if s("introduction").has("children"){s("introduction").children}else{(s("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if slot-has-title{
      for it in slot-nodes{
        if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
      }
    }else{heading([引言],numbering:none);s("introduction")}}
  s("body")
  if has("conclusion"){{
    let section-content = s("conclusion")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if section-titled {
      for it in section-nodes {
        if it.func() == heading and it.depth == 1 { { set heading(numbering:none); it } } else { it }
      }
    } else { heading([结语],numbering:none); section-content }
  }}
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading([参考文献：],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)
  }
  if has("appendix"){heading([附录],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
