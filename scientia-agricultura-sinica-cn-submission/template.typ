#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let plain(c)=block(breakable:true,{set par(first-line-indent:0pt);c})
  let tag(k,c)=plain([#strong(k)#c])
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
  let units=authors.map(units-of).flatten().dedup()
  let unit-line(u,en)=if not en{u}else{authors.map(a=>a.at("affiliation_list",default:())).flatten().filter(x=>x.at("name",default:"")==u).map(x=>x.at("name_en",default:"")).filter(x=>x!=none and x!="").at(0,default:"")}
  let people(en:false)={
    let name=if en {"name_en"}else{"name"}
    let field=if en {"affiliation_en"}else{"affiliation"}
    let group=authors.filter(a=>a.at(name,default:"")!="")
    if group.len()>0{
      align(center,plain(group.map(a=>{
        let idx=units-of(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
        let shared=if units.len()>1 and idx!="" {super(idx)}else{[]}
        let mark=if a.at("corresponding",default:false)==true {super(text("*"))}else{[]}
        let who=a.at(name)
        let parts=who.split(" ")
        let formatted=if en and a.name.match(regex("^[\\p{Han}·]+$"))!=none and parts.len()>1 {
          upper(parts.first())+" "+parts.slice(1).join("")
        }else{who}
        [#formatted#shared#mark]
      }).join(if en {", "}else{"，"})))
      let lines=units.enumerate().map(((i,u))=>{
        let line=unit-line(u,en)
        if line!="" {[#if units.len()>1 {str(i+1)+". "}#line]}
      }).filter(x=>x!=none)
      if lines.len()>0 {align(center,plain(lines.join(if en {"; "}else{"；"})))}
    }
  }
  let a=authors.at(0,default:(:))
  let contact(who, label)={
    let details=(
      if who.at("title",default:"")!="" {who.title},
      if who.at("degree",default:"")!="" {who.degree},
      if who.at("phone",default:"")!="" {[电话：#who.phone]},
      if who.at("fax",default:"")!="" {[传真：#who.fax]},
      if who.at("email",default:"")!="" {[E-mail: #link("mailto:"+who.email,who.email)]},
    ).filter(x=>x!=none)
    if details.len()>0 {[#label#who.name，#details.join[，]]}
  }
  let notes=(
    if get("funding")!="" {[基金项目：#get("funding")]},
    if a!=(:) {contact(a,[作者简介：])},
    ..authors.filter(who=>who.at("corresponding",default:false)==true).map(who=>contact(who,[通信作者：])),
  ).filter(x=>x!=none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:25mm),numbering:"1",number-align:bottom+center)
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
  align(center,plain([#text(font:zh-sans,size:17pt,weight:"bold",meta.title)#if named and notes.len()>0 {footnote(notes.join(linebreak()))}]))
  people()
  if "abstract" in slots {tag([摘要：],slots.abstract)}
  if meta.keywords_list.len()>0 {tag([关键词：],meta.keywords_list.join("；"))}
  {
    set text(font:latin-serif,lang:"en")
    if get("title_en")!="" {align(center,plain(text(size:14pt,weight:"bold",get("title_en"))))}
    people(en:true)
    if "abstract-en" in slots {tag([Abstract: ],slots.at("abstract-en"))}
    if meta.keywords_en_list.len()>0 {tag([Keywords: ],meta.keywords_en_list.join("; "))}
  }
  if named and "author-contact" in slots {plain(text(size:9pt,slots.at("author-contact")))}
  {
    show heading.where(level:1): h=>if h.body in ([引言],[Introduction]) {
      heading(numbering:none)[0  #h.body]
      context counter(heading).update(0)
    }else{h}
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    slots.body
  }
  if named and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
  if slots.bibliography!=none {
    heading(numbering:none)[参考文献]
    set text(size:10pt)
    render-bib(slots.bibliography)
  }
}
