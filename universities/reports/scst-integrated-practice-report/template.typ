#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let cw=(..latin-serif,..zh-serif)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:35mm,right:25mm),header:none,footer:none)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:12pt,spacing:12pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let pre=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
    block(width:100%,sticky:true,above:10pt,below:6pt,
      text(pre+h.body,weight:if h.depth<=2{"bold"}else{"regular"}))
  }
  {
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
    align(center,strong(meta.title))
    if meta.at("subtitle",default:"")!=""{align(center,meta.subtitle)}
    if names.len()>0{align(center,names.join("、"))}
  }
  if has("abstract"){parbreak();[#strong[摘要：]#s("abstract")]}
  if meta.keywords_list.len()>0{parbreak();[#strong[关键词：]#meta.keywords_list.join("；")]}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
  for (k,t) in (("introduction",[引言]),("role-overview",[岗位概况])){
    if has(k){if k=="introduction"{let intro-content=s(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{for item in intro-nodes{
      if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
    }}else{heading(t,numbering:none);intro-content}}else{heading(t,numbering:none);s(k)}}
  }
  s("body")
  if has("conclusion"){{
    let section-content = s("conclusion")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if section-titled {
      for it in section-nodes {
        if it.func() == heading and it.depth == 1 { { set heading(numbering:none); it } } else { it }
      }
    } else { heading([结论],numbering:none); section-content }
  }}
  if not meta.is_blind and has("acknowledgements"){heading([致谢],numbering:none);s("acknowledgements")}
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){heading([参考文献],numbering:none);render-bib(s("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt)}
  if has("appendix"){heading([附录],numbering:none);counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
}
