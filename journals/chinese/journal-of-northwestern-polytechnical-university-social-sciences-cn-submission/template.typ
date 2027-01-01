#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],(), "")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let part=g("document_part",d:"main")
  let safe(k)=if named{k}else{k+"-blind"}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos();let p=("一、","（一）","1.","（1）","①");numbering(p.at(calc.min(n.len(),5)-1),n.last())
  })
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  set table(inset:(x:5pt,y:4pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)")
  let nc=counter("npu-endnote")
  let circ(n)=numbering("①",n)
  show footnote:f=>{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,origin:f.location(),body:f.body))<npu-endnote>#link(label("npu-note-"+str(n)),super(circ(n)))]
    }
  }
  show footnote.entry:e=>context{if not query(<npu-endnote>).any(m=>m.value.origin==e.note.location()){e}}
  let endnotes()=context{
    let es=query(<npu-endnote>).map(m=>m.value)
    if es.len()>0 or has(s("notes")){
      heading(numbering:none)[注释]
      for e in es{block(width:100%,[#metadata(none)#label("npu-note-"+str(e.n))#circ(e.n) #e.body])}
      if has(s("notes")){s("notes")}
    }
  }
  let line(c,font:zh-serif,size:12pt,bold:false,align-to:left)=block(width:100%,below:5pt,{
    set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false)
    align(align-to,c)
  })
  let title()={
    line(meta.title,font:zh-strong,size:18pt,bold:true,align-to:center)
    if has(g("title_en")){line(g("title_en"),font:latin-serif,size:14pt,bold:true,align-to:center)}
  }
  let sec(k,label,level:1)=if has(s(k)){heading(numbering:none,level:level,label);s(k)}
  let author-page()={
    title()
    heading(numbering:none)[作者信息]
    if named{
      for a in authors{
        line(a.name,bold:true)
        if has(a.at("name_en",default:"")){line(a.name_en,font:latin-serif)}
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if units.len()>0{line(units.join("；"))}
        for (lab,k) in (("单位英文名","affiliation_en"),("部门","department"),("职称","position"),("学位","degree"),("出生年月","birth_date"),("性别","gender"),("籍贯","birthplace"),("民族","ethnicity"),("职务","role"),("邮政编码","postcode"),("研究方向","research_direction"),("现址","present_address"),("附注","note"),("通信地址","address"),("所在城市","location"),("联系电话","phone"),("电子邮箱","email"),("ORCID","orcid")){
          if has(a.at(k,default:"")){line([#lab：#a.at(k)])}
        }
      }
      for (k,label) in (("author_bio","作者简介"),("funding","基金项目"),("contact","联系方式")){
        if has(g(k)){line([#label：#g(k)])}
      }
      sec("biography",[作者简介])
    }
    if has(g("word_count")){line([字数：#g("word_count")])}
    sec(safe("acknowledgements"),[致谢])
    sec(safe("author-contributions"),[作者贡献])
    sec(safe("conflicts"),[利益冲突声明])
    sec(safe("data-availability"),[数据可用性声明])
  }
  let bib()={
    let entries=slots.at("bib_entries",default:())
    if has(s("bib_manual")) or entries.len()>0{
      heading(numbering:none)[参考文献]
      if has(s("bib_manual")){render-bib(s("bib_manual"),size:10.5pt,leading:5pt,entry-spacing:5pt)}
      let arranged=entries
      if arranged.len()>0{render-bib(oni-bib-default(entries:arranged),size:10.5pt,leading:5pt,entry-spacing:5pt)}
    }else if has(s("bibliography")){
      heading(numbering:none)[参考文献]
      render-bib(s("bibliography"),size:10.5pt,leading:5pt,entry-spacing:5pt)
    }
  }
  let appendix()=if has(s("appendix")){
    let x=s("appendix")
    let nodes=x.at("children",default:(x,))
    let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:0)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:nodes.len())
      {
        set heading(supplement:[附录],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:10pt,below:6pt,sticky:true,strong([附录 #letter #if h.body!=[附录]{h.body}]))
        if starts.len()==0{heading(level:1,[附录])}
        nodes.slice(start,stop).join()
      }
    }
  }
  if part=="author-page"{author-page();return}
  if part=="supplement"{title();heading(numbering:none)[补充材料];s("supplement");endnotes();return}
  title()
  if named{
    let ns=authors.map(a=>a.name)
    if ns.len()>0{line(ns.join("；"),align-to:center)}
    let es=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if es.len()>0{line(es.join("; "),font:latin-serif,align-to:center)}
    let un=authors.map(a=>a.at("affiliation_list",default:())).flatten().map(u=>u.at("name",default:"")).filter(has).dedup()
    if un.len()>0{line(un.join("；"),align-to:center)}
    if part=="main"{
      if has(g("author_bio")){line([作者简介：#g("author_bio")])}
      if has(g("funding")){line([基金项目：#g("funding")])}
      if has(g("contact")){line([联系方式：#g("contact")])}
      sec("biography",[作者简介])
    }
  }
  if has(g("classification")){line([中图分类号：#g("classification")])}
  if has(s("abstract")){line([#strong[摘 要：]#s("abstract")])}
  if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(s("abstract-en")){line([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  s("body");s("tables");s("figures")
  sec(safe("ai-declaration"),[人工智能使用说明])
  if part!="complete"{
    sec(safe("acknowledgements"),[致谢])
    sec(safe("author-contributions"),[作者贡献])
    sec(safe("conflicts"),[利益冲突声明])
    sec(safe("data-availability"),[数据可用性声明])
  }
  appendix()
  if has(s("supplement")){sec("supplement",[补充材料])}
  endnotes()
  bib()
  if part=="complete"{pagebreak(weak:true);author-page()}
}
