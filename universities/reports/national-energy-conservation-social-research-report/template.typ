#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let leading=3pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:20mm,y:25mm),header:none,footer:align(center,context text(counter(page).display("1"),font:latin-serif,size:10.5pt)))
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
  set heading(numbering:(..n)=>{
    let x=n.pos()
    if x.len()==1 {numbering("1",..x)}
    else {numbering("1.1",..x)}
  })
  show heading: set block(above:leading,below:leading)
  show heading.where(level:1): set text(font:hei,weight:"bold",size:14pt)
  show heading.where(level:2): set text(font:song,weight:"bold",size:12pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
  show table.cell: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    align(center,text(size:16pt,font:hei,weight:"bold",meta.title))
    if not meta.is_blind {
      if names.len()>0 {
        align(center,names.join("，"))
      }
      if m("school_department")!="" {align(center,m("school_department"))}
    }
  }
  if "abstract" in slots {
    v(leading)
    align(left,text([摘要],font:hei,weight:"bold"))
    slots.abstract
    if meta.keywords_list.len()>0 {
      parbreak();text([关键词：],weight:"bold");meta.keywords_list.join("；")
    }

    v(leading)
  }
  slots.body
  if "conclusion" in slots {{
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if section-titled {
      for it in section-nodes {
        if it.func() == heading and it.depth == 1 { { set heading(numbering:none,outlined:false); it } } else { it }
      }
    } else { heading(numbering:none,outlined:false)[结束语]; section-content }
  }}
  if slots.bibliography not in (none,[]) {
    heading(numbering:none,outlined:false)[参考文献];render-bib(slots.bibliography)
  }
  if "appendix" in slots {heading(numbering:none,outlined:false)[附录];slots.appendix}
}
