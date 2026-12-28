#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let get(k) = meta.at(k,default:"")
  let aff = authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(s=>s!="").dedup()
  let contacts = authors.filter(a=>a.at("corresponding",default:false)).map(a=>{
    let info = (
      if a.at("orcid",default:"")!="" {[ORCID：#a.orcid]},
      if a.at("email",default:"")!="" {[邮箱：#a.email]},
    ).filter(x=>x!=none)
    [#a.name#if info.len()>0 { [，#info.join("，")] }]
  })
  let contact = if get("author_contact")!="" {get("author_contact")} else {contacts.join("；")}
  let funding = named and get("funding")!=""
  let has-contact = named and (get("author_contact")!="" or contacts.len()>0)
  let plain(c) = {set par(first-line-indent:0pt,justify:false);c}
  let tag(k,c) = {
    set par(first-line-indent:0pt,justify:true)
    [#strong(k) #c]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:22mm,top:25mm,bottom:20mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:2em,justify:true,leading:4.5pt,spacing:4.5pt)
  set heading(numbering:(..ns)=>{
    let p=ns.pos()
    if p.len()<=3 {numbering("1.1",..p)} else {numbering("（1）",p.last())}
  })
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:4.5pt,sticky:true)
  show heading.where(level:2):set text(font:zh-serif,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,weight:"bold")
  show heading.where(level:4):set text(font:zh-serif,weight:"regular")
  set footnote(numbering:n=>{
    if funding and n==1 {"*"}
    else if has-contact and n==(if funding {2}else{1}) {if funding {"**"}else{"*"}}
    else {
      let k=n - int(funding) - int(has-contact)
      if k>=1 and k<=20 {str.from-unicode(9311+k)}else{numbering("1",calc.max(1,k))}
    }
  })
  set footnote.entry(separator:line(length:32%,stroke:.5pt),gap:4pt,clearance:9pt)
  show footnote.entry:set text(size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  align(center,plain([#text(font:zh-serif,size:16pt,weight:"bold",meta.title)#if funding {footnote(get("funding"))}]))
  if named and authors.len()>0 {
    align(center,plain([#authors.map(a=>a.name).join("　")#if has-contact {footnote([通讯作者：#contact])}]))
  }
  if "abstract" in slots {tag([摘要],slots.abstract)}
  if meta.keywords_list.len()>0 {tag([关键词],meta.keywords_list.join("　"))}
  if get("clc")!="" {tag([分类号],get("clc"))}
  v(4.5pt)
  slots.body
  if "appendix" in slots {{
      let ap-content=slots.appendix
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
  if named and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
  if slots.bibliography!=none or slots.bib_entries.len()>0 {
    heading(numbering:none)[参考文献]
    render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:4pt)
  }
  if named and aff.len()>0 {
    block(breakable:false,{
      for unit in aff {
        let people=authors.filter(a=>a.affiliation_list.any(u=>u.name==unit)).map(a=>a.name)
        if aff.len()==1 {tag([作者单位],unit)}
        else {tag([作者单位],[#people.join("、")：#unit])}
      }
    })
  }
  if named and "author-contributions" in slots {
    block(sticky:true,plain(text(weight:"bold",[作者贡献说明])))
    plain(slots.at("author-contributions"))
  }
  if get("title_en")!="" or "abstract-en" in slots {
    {
      set text(font:latin-serif,lang:"en",size:10.5pt)
      set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
      if get("title_en")!="" {align(center,block(sticky:true,text(size:13pt,weight:"bold",get("title_en"))))}
      let names=authors.filter(a=>a.at("name_en",default:"")!="").map(a=>a.name_en)
      if names.len()>0 {align(center,block(text(font:latin-sans,names.join("　"))))}
      if "abstract-en" in slots {block([Abstract: #slots.at("abstract-en")])}
      if meta.keywords_en_list.len()>0 {block([Keywords: #meta.keywords_en_list.join("; ")])}
    }
  }
}
