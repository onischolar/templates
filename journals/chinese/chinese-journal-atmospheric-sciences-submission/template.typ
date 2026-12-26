
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let plain(c)=block(breakable:true,{set par(first-line-indent:0pt);c})
  let tag(k,c)=plain([#strong(k)#c])
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let au(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(v=>v not in ("",none)).dedup()
  let units=authors.map(au).flatten().dedup()
  let people(en:false)={
    let name=if en {"name_en"}else{"name"}
    let group=authors.filter(a=>a.at(name,default:"")!="")
    if group.len()>0{
      align(center,plain(group.map(a=>{
        let ix=au(a).map(u=>str(units.position(x=>x==u)+1))
        let shared=if units.len()>1 and ix.len()>0 {super(ix.join(","))}else{[]}
        let mark=if a.at("corresponding",default:false)==true {super(text("*"))}else{[]}
        [#a.at(name)#shared#mark]
      }).join(if en {", "}else{"，"})))
      let lines=units.enumerate().map(((i,u))=>{
        let a=raw.find(at=>at.at("name",default:"")==u and at.at("name_en",default:"") not in ("",none))
        let v=if not en{u}else if a!=none{a.name_en}else{""}
        if v!="" {[#if units.len()>1 {str(i+1)+". "}#v]}
      }).filter(x=>x!=none)
      if lines.len()>0 {align(center,plain(lines.join(if en {"; "}else{"；"})))}
    }
  }
  let a=authors.at(0,default:(:))
  let intro=a.at("biography",default:"")
  let email=a.at("email",default:"")
  let notes=(
    if get("funding")!="" {[资助项目：#get("funding")]},
    if intro!="" {[第一作者简介：#a.name，#intro]},
    if email!="" {[E-mail: #link("mailto:"+email,email)]},
  ).filter(x=>x!=none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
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
  slots.body
  if "appendix" in slots {heading(numbering:none)[附录];{set heading(numbering:"A.1");counter(heading).update(0);slots.appendix}}
  if named and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
  if slots.bibliography!=none {
    heading(numbering:none)[参考文献]
    let translations=meta.at("reference_english",default:(:))
    let numeric=slots.bib_entries.any(e=>e.label!=none)
    let entries=if numeric{slots.bib_entries}else{slots.bib_entries.sorted(key:e=>e.at("order",default:e.index))}
    let ordered=if numeric{entries}else{entries.filter(e=>e.lang.starts-with("zh"))+entries.filter(e=>not e.lang.starts-with("zh"))}
    let prepared=ordered.map(e=>{
      let original=translations.at(e.key,default:"")
      if e.lang=="zh" and original!="" {e + (body:[#e.body#linebreak()#text(lang:"en",original)],)}else{e}
    })
    set text(size:10pt)
    {set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:4pt);slots.at("bib_manual", default: none)}
    oni-bib-default(mode:"hanging",entries:prepared,hanging-indent:2em,leading:5pt,entry-spacing:4pt)
  }
}
