#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[],[ ],())
  let data=field("article_type")=="data"
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let en-unit(u)=all.find(a=>a.name==u and ok(a.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let ids=a.affiliation_list.map(x=>x.name).filter(x=>x in units and (not en or en-unit(x)!=none)).dedup().map(x=>str(units.position(y=>y==x)+1))
    if ok(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if ok(field("equal_authors")) and a.name in field("equal_authors").split("，"){super("#")}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(ok).join(if en{", "}else{"，"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:if data{31.8mm}else{23mm},y:25mm),numbering:"1",number-align:right+bottom)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  set par.line(numbering:n=>text(font:latin-serif,size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if not data
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  let line(c,size:11pt,font:zh-serif,bold:false,space:4pt,sticky:false)=if ok(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
      c
    })
  }
  let notes=()
  if not meta.is_blind {
    if ok(field("funding")){notes.push([资助项目：#field("funding")])}
    if ok(field("funding_en")){notes.push(text(font:latin-serif,[This work was supported by #field("funding_en")]))}
    if ok(field("correspondence")){notes.push(text(font:latin-serif,[\*Corresponding author. E-mail: #field("correspondence")]))}
    let dates=(("Received",field("received")),("Accepted",field("accepted")),("Published online",field("online"))).filter(((label,value))=>ok(value))
    if dates.len()>0{notes.push(text(font:latin-serif,dates.map(((label,value))=>[#label: #value]).join("; ")))}
  }
  line([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],size:22pt,font:zh-strong,bold:true,space:12pt,sticky:true)
  if notes.len()>0{counter(footnote).update(0)}
  line(names(),size:14pt,font:zh-fangsong,sticky:true)
  for (n,u) in units.enumerate(){line([#if units.len()>1{str(n+1);h(.5em)}#u],size:10pt,space:2pt,sticky:true)}
  if ok(slot("abstract")){line([#strong[摘　要：]#slot("abstract")],font:zh-kai,space:7pt)}
  if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("；")],font:zh-kai)}
  let labels=(
    ("dataset_title","数据库(集)名称","Title"),
    ("dataset_authors","作者","Data author(s)"),
    ("dataset_contact","通信作者","Data corresponding author"),
    ("dataset_summary","数据内容简介","Database/Dataset composition"),
    ("dataset_period","数据产生时间","Time range (data generation time)"),
    ("dataset_area","地理区域","Geographical scope"),
    ("dataset_size","文件大小","File size"),
    ("dataset_volume","数据量","Data volume"),
    ("dataset_format","数据格式","Data format"),
    ("dataset_url","数据存储地址","Data link"),
  )
  let profile(en:false)={
    let items=labels.filter(((k,zh,english))=>not meta.is_blind or k not in ("dataset_authors","dataset_contact")).map(((k,zh,english))=>(if en{english}else{zh},field(k+(if en{"_en"}else{""})))).filter(((k,v))=>ok(v))
    if not en and ok(field("dataset_citation")){items.push(("数据引用格式",field("dataset_citation")))}
    if items.len()>0{
      line(if en{[Database/Dataset Profile]}else{[数据库(集)基本信息简介]},font:if en{latin-serif}else{zh-strong},size:10.5pt,bold:true,sticky:true,space:8pt)
      set text(font:if en{latin-serif}else{zh-serif},size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      table(columns:(34%,1fr),align:left+top,stroke:(x:0pt,y:0.6pt),inset:(x:5pt,top:4pt,bottom:6pt),..items.map(((k,v))=>(if en{strong(k)}else{k},v)).flatten())
    }
  }
  if data{profile()}
  line(field("title_en"),font:latin-serif,size:18pt,bold:true,space:12pt,sticky:true)
  line(names(en:true),font:latin-serif,size:12pt,bold:true,sticky:true)
  for (n,u) in units.enumerate().filter(((n,u))=>en-unit(u)!=none){line([#if units.len()>1{str(n+1);h(.5em)}#en-unit(u).name_en],font:latin-serif,size:10pt,space:2pt,sticky:true)}
  if ok(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:12pt,space:7pt)}
  if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:12pt)}
  if data{profile(en:true)}
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(font:if data{zh-fangsong}else{zh-strong},size:if data{16pt}else{11pt})
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:1): it => {
    if data and it.body in ([引言],[前言],[绪论]){counter(heading).update(0)}
    else if it.body in ([引言],[前言],[绪论]){counter(heading).update(0);it.body}
    else{it}
  }
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  show figure.caption:set align(left)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if data and ok(field("data_availability")){heading[数据（集）可用性声明];field("data_availability")}
  if not meta.is_blind and ok(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if not meta.is_blind and ok(field("author_contribution")){heading(numbering:none)[作者贡献声明];field("author_contribution")}
  if ok(field("conflict")){heading(numbering:none)[作者利益冲突公开声明];field("conflict")}
  if ok(slot("appendix")){{
      let ap-content=slot("appendix")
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
  if ok(slot("bibliography")) or ok(slot("bib_manual")){
    line([REFERENCES],font:latin-serif,size:12pt,bold:data,sticky:true,space:7pt)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:if data{4pt}else{1pt},spacing:if data{4pt}else{1pt},justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:if data{4pt}else{1pt})
  }
}
