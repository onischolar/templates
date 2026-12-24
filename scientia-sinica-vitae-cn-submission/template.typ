#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let plain(c)=block(breakable:true,{set par(first-line-indent:0pt);c})
  let tag(k,c)=plain([#strong(k)#c])
  let blocks(a)=a.at("affiliation_list",default:())
  let unit-names(a)=blocks(a).map(u=>u.name).filter(x=>x!="").dedup()
  let units=authors.map(unit-names).flatten().dedup()
  let people(en:false)={
    let name=if en {"name_en"}else{"name"}
    let group=authors.filter(a=>a.at(name,default:"")!="")
    if group.len()>0{
      align(center,plain(group.map(a=>{
        let indices=unit-names(a).map(u=>str(units.position(x=>x==u)+1))
        let shared=if units.len()>1 and indices.len()>0 {super(indices.join(","))}else{[]}
        let mark=if a.at("corresponding",default:false)==true {super(text("*"))}else{[]}
        [#a.at(name)#shared#mark]
      }).join(if en {", "}else{"，"})))
      let lines=units.enumerate().map(((i,u))=>{
        let connected=group.map(blocks).flatten().filter(x=>x.name==u)
        if connected.len()>0{
          let english=connected.map(x=>x.at("name_en",default:"")).find(x=>x!="")
          let label=if en and english!=none{english}else{u}
          [#if units.len()>1 {str(i+1)+". "}#label]
        }
      }).filter(x=>x!=none)
      if lines.len()>0 {align(center,plain(lines.join(if en {"; "}else{"；"})))}
    }
  }
  let corresponding=authors.filter(a=>a.at("corresponding",default:false)==true and a.at("email",default:"")!="")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:35mm,y:24mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:2em,justify:true,leading:6pt,spacing:7pt)
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-sans,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:12pt,below:6pt)
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  show footnote.entry:set text(size:9pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):b=>if f.caption!=none and b.body.func()!=align {
      let first=b.body.at("children",default:(b.body,)).first().at("text",default:"")
      if first.starts-with("("){b}else{
        context text(size:10pt,lang:"en")[Fig. #f.caption.counter.display(f.numbering) #b.body]
        parbreak()
      }
    }else{b}
    f
  }
  show figure.where(kind:table):f=>{
    let c=f.body.at("children",default:())
    if f.caption!=none and c.len()==2 and c.first().func()==table{
      let n=context f.caption.counter.display(f.numbering)
      block(breakable:true,{
        f.caption
        {show align:_=>[];show block.where(above:.35em):b=>if b.body.func()!=align{
          block(sticky:true,above:2pt,text(size:10pt,lang:"en")[Table #n #b.body])
        };c.last()}
        c.first()
        {show block:b=>if b.body.func()==align {b};c.last()}
      })
    }else{f}
  }
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:4pt,y:3.5pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:4pt)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:1pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  align(center,plain(text(font:zh-sans,size:17pt,weight:"bold",meta.title)))
  if get("subtitle")!="" {align(center,plain(text(font:zh-sans,size:13pt,weight:"bold",get("subtitle"))))}
  people()
  if corresponding.len()>0 {
    plain(text(size:9pt)[通信作者：#corresponding.map(a=>[#a.name（#link("mailto:"+a.email,a.email)）]).join[；]])
  }
  if named and get("funding")!="" {tag([基金资助：],get("funding"))}
  if "abstract" in slots {tag([摘要：],slots.abstract)}
  if meta.keywords_list.len()>0 {tag([关键词：],meta.keywords_list.join("；"))}
  if named and "author-contact" in slots {plain(text(size:9pt,slots.at("author-contact")))}
  {
    show heading.where(level:1): h=>if h.body in ([引言],[前言],[Introduction]) {
      context counter(heading).update(0)
    }else{h}
    slots.body
  }
  if "appendix" in slots {heading(numbering:none)[附录];{set heading(numbering:"A.1");counter(heading).update(0);slots.appendix}}
  if named and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
  if slots.at("bibliography",default:none) not in (none,[]) {
    heading(numbering:none)[参考文献]
    let translations=meta.at("reference_english",default:(:))
    let items=slots.bib_entries.map(e=>{
      let translated=translations.at(e.key,default:"")
      if e.lang=="zh" and translated!="" {e+(body:[#text(lang:"en",translated) \[#e.body\]],)}else{e}
    })
    set text(size:10pt)
    {set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:4pt);slots.at("bib_manual", default: none)}
    if items.len()>0{oni-bib-default(mode:"hanging",entries:items,hanging-indent:2em,leading:5pt,entry-spacing:4pt)}
  }
  {
    set text(font:latin-serif,lang:"en")
    if get("title_en")!="" {align(center,plain(text(size:14pt,weight:"bold",get("title_en"))))}
    people(en:true)
    if "abstract-en" in slots {tag([Abstract: ],slots.at("abstract-en"))}
    if meta.keywords_en_list.len()>0 {tag([Keywords: ],meta.keywords_en_list.join("; "))}
  }
}
