#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let b=meta.is_blind
  let p(k)=if b{""}else{g(k)}
  let a=if b{()}else{meta.authors.map(x=>x.name)}
  let foreign=g("foreign_body")==true
  let face=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(x:31.7mm,y:25.4mm))
  let word(k,f)=if g(k)==""{f}else{g(k)}
  let title-en=word("title_en",meta.title)
  let new()=pagebreak(weak:true)
  let leaf(x)=page(..sheet,numbering:none,header:none,footer:none,{set par(spacing:0pt);x})
  let c(x,n:15pt,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:5pt)
    text([#x],size:n,weight:w)
  })
  let breakleaf(x)={new();x}
  let insert(k)=if p(k)!=""{
    let raw=g(k+"_count")
    let count=if raw.match(regex("^[1-9][0-9]?$"))==none{1}else{int(raw)}
    oni-embed-pdf-pages(p(k),pages:range(1,count+1))
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:a)
  set page(..sheet,numbering:none,header:none,footer:none)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  insert("cover_pdf")
  leaf({
    set text(font:face)
    v(42mm);c([上海外国语大学学士学位论文],n:18pt)
    v(.8fr);c(meta.title,n:18pt,w:"bold")
    if g("subtitle")!=""{v(6pt);c([——#g("subtitle")],n:15pt)}
    if title-en!=meta.title{v(8pt);c(title-en,n:16pt)}
    v(.8fr)
    for x in (p("college"),g("major"),a.join("、"),if p("advisor")==""{""}else{[指导教师：#p("advisor")]}){
      if x!=""{c(x,n:15pt);v(8pt)}
    }
    v(.5fr);c(g("date"),n:15pt);v(22mm)
  })
  if g("english_title_page")==true{
    leaf({
      v(17mm);c([Shanghai International Studies University],n:18pt)
      v(.75fr);c(upper(title-en),n:18pt)
      if g("subtitle_en")!=""{v(7pt);c(g("subtitle_en"),n:15pt)}
      v(.7fr);c([A Thesis],n:15pt);v(10pt)
      if p("college_en")!=""{c([Submitted to #p("college_en")],n:15pt);v(10pt)}
      c([In Partial Fulfillment of Requirements for],n:15pt);v(10pt)
      c([Degree of Bachelor of #word("degree_en","Arts")],n:15pt)
      if g("major_en")!=""{v(10pt);c(g("major_en"),n:15pt)}
      v(.5fr)
      if p("author_en")!=""{c([By #p("author_en")],n:15pt);v(12pt)}
      if p("advisor_en")!=""{c([Under Supervision of #p("advisor_en")],n:15pt)}
      v(.45fr);c(g("date_en"),n:15pt);v(11mm)
    })
  }
  if not b{
    if s("acknowledgements")!=[]{breakleaf({c([致谢辞],n:16pt,w:"bold");v(12pt);s("acknowledgements")})}
    if p("integrity_pdf")!=""{insert("integrity_pdf")}
    else{leaf({
      v(26mm);c([上海外国语大学毕业论文],n:16pt,w:"bold");v(10pt)
      c([诚信声明],n:16pt,w:"bold");v(25pt)
      set par(leading:13pt)
      [本人郑重申明：所呈交的毕业论文是本人在教师指导下，在上海外国语大学学习期间独立研究所取得的成果。据本人所知，论文中除已注明部分以外不包含他人已公开的研究成果。如有不实，本人将承担由此带来的一切责任。]
      v(28pt);align(right,[论文作者签名：　　　　　　　]);v(12pt)
      align(right,[年　　　月　　　日])
    })}
  }
  if s("abstract")!=[]{
    breakleaf({
      c(meta.title,n:15pt);v(14pt)
      block({set par(first-line-indent:0pt);strong([摘要])});v(7pt);s("abstract")
      if meta.keywords_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);[关键词：#meta.keywords_list.join("，")]})}
    })
  }
  if s("abstract-en")!=[]{
    breakleaf({
      set text(font:latin-serif+zh-serif,lang:"en")
      c(title-en,n:16pt);v(14pt)
      block({set par(first-line-indent:0pt);text(word("abstract_label","Abstract"),size:12pt)});v(7pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#word("keywords_label","Keywords:") #meta.keywords_en_list.join(", ")]})}
    })
  }
  let cn(..xs)={
    let nums=xs.pos()
    numbering(("一","（一）","1","（1）","1）").at(nums.len() - 1,default:"1"),nums.last())
  }
  let roman(..xs)={
    let nums=xs.pos()
    numbering(("I","A","1","1)","a").at(nums.len() - 1,default:"1"),nums.last())
  }
  let fm=if not foreign{cn}else if g("roman_headings")==true{roman}else{"1.1"}
  let names(x)={
    let kids=if x.func()==[].func(){x.children}else{(x,)}
    let cu=k=>k.at("text",default:"")
    if kids.any(k=>cu(k).contains("|")){
      let both=((),())
      let target=0
      for k in kids{
        if target==0 and cu(k).contains("|"){
          let halves=cu(k).split("|")
          both.at(0).push(text(halves.first().trim(at:end)))
          both.at(1).push(text(halves.slice(1).join("|").trim(at:start)))
          target=1
        }else{both.at(target).push(k)}
      }
      (both.first().sum(default:[]),both.last().sum(default:[]))
    }else{(x,x)}
  }
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.depth==1
  let in-body=nodes(slots.body)
  let toc(en)=context{
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    for entry in query(heading.where(outlined:true)).filter(h=>h.level<=3){
      let n=entry.level
      let z=names(entry.body).at(if en{1}else{0})
      let count=counter(page).at(entry.location()).first()
      let prefix=if entry.numbering==none{[]}else{numbering(entry.numbering,..counter(heading).at(entry.location()))}
      link(entry.location(),block(inset:(left:(n - 1)*1.25em),[
        #prefix#if prefix!=[]{h(.5em)}#z#h(.25em)#box(width:1fr,repeat[.])#h(.25em)#count
      ]))
    }
  }
  if in-body.any(root){
    breakleaf({c([目录],n:12pt);v(12pt);toc(false)})
    breakleaf({c(word("contents_label","Contents"),n:12pt);v(12pt);toc(true)})
  }
  new()
  set page(..sheet,numbering:none,header:none,
    footer:context c(counter(page).display("1"),n:10.5pt),footer-descent:8mm)
  counter(page).update(1)
  set heading(numbering:fm)
  show heading:it=>{
    let n=it.level
    set par(first-line-indent:0pt,justify:false,leading:6pt)
    let z=names(it.body).at(if foreign{1}else{0})
    context{
      let prefix=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
      block(above:12pt,below:7pt,sticky:true,text([#prefix#if prefix!=[]{h(.55em)}#z],
        size:(16pt,15pt,14pt,12pt).at(n - 1,default:12pt),weight:"bold"))
    }
  }
  show footnote.entry:set text(size:10.5pt)
  let endnotes=g("endnotes")==true
  let note-rule(it)=if endnotes{
    counter("shisu-ug-note").step()
    context{
      let n=counter("shisu-ug-note").get().first()
      [#metadata((n:n,body:it.body))<shisu-ug-note>]
      super(link(label("shisu-ug-note-"+str(n)),str(n)))
    }
  }else{it}
  set footnote.entry(separator:none) if endnotes
  show footnote.entry:it=>if endnotes{[]}else{it}
  show footnote:note-rule
  slots.body
  if endnotes{
    set footnote.entry(separator:none)
    show footnote.entry:_=>[]
    show footnote:it=>it.body
    context{
      let notes=query(<shisu-ug-note>)
      if notes.len()>0{
        heading([注释 | Notes],numbering:none)
        set text(size:10.5pt)
        for x in notes{let j=x.value;[#par([#super(str(j.n)) #j.body])#label("shisu-ug-note-"+str(j.n))]}
      }
    }
  }
  if s("notes")!=[]{heading([注释 | Notes],numbering:none);text(s("notes"),size:10.5pt)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading([参考文献 | #word("bibliography_label","References")],numbering:none)
    let es=slots.bib_entries
    let zh(e)=e.lang.starts-with("zh")
    let groups=(es.filter(zh),es.filter(x=>not zh(x)))
    render-bib(slots.at("bib_manual", default: none),size:10.5pt,leading:5.25pt,entry-spacing:0pt)
    if es.len()>0{
      for group in (if foreign{groups.rev()}else{groups}){
        if group.len()>0{render-bib(oni-bib-default(entries:group),size:10.5pt,leading:5.25pt,entry-spacing:0pt)}
      }
    }
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if s("appendix")not in (none,[],[ ]){pagebreak(weak:true);render-appendix(s("appendix"), bare:{heading([附录 | Appendix],numbering:none)})}
  insert("record_pdf");insert("proposal_pdf");insert("opening_pdf");insert("review_pdf");insert("defense_pdf")
}
