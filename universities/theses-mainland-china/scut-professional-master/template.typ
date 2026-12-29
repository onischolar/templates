#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  let g(k, default: "") = meta.at(k, default: default)
  let blind = meta.is_blind
  let single = not blind and g("single_blind") == true
  let review = blind or single
  let printing = not review and g("duplex_print") == true
  let entry(label, value)=if value!="" {[#label#value]} else {[]}
  let author = if blind { "" } else { meta.authors.map(a => a.name).join("、") }
  let full = [华南理工大学硕士学位论文]
  let hei = latin-serif.slice(0, 5) + zh-sans.slice(3)
  let centered(c, n, font: hei, weight: "regular") = align(center, text(c, size:n, font:font, weight:weight))
  let side(c) = page(paper:"a4", margin:25mm, header:none, footer:none,c)
  let blank() = if printing { side([]) }
  let named-slot(k) = if k in slots and not review { slots.at(k) }
  set document(title:meta.title, author:if blind { () } else { meta.authors.map(a => a.name) })
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:0.82em,bottom-edge:0.18em)
  set par(leading:8.2pt,spacing:8.2pt,first-line-indent:(amount:2em,all:true),justify:true)
  if g("approved_english")==true and g("export_chinese_abridgment")==true and "chinese-abridgment" in slots {
    return {
      set page(paper:"a4",margin:25mm,numbering:"1")
      centered(meta.title,22pt,weight:"bold")
      v(15pt)
      centered([学位论文中文缩写版],18pt,weight:"bold")
      v(15pt)
      slots.at("chinese-abridgment")
    }
  }
  side({
    set par(first-line-indent:0pt,justify:false)
    if not review and g("archive_classification")!="" {
      align(right,text(size:10.5pt)[#g("archive_classification")★#g("archive_term")　#g("archive_copy")])
      v(71.8pt)
    } else { v(if review {83pt}else{80.5pt}) }
    align(center, image(if review { "assets/wordmark-review.png" } else { "assets/wordmark-named.png" },width:if review {344pt}else{340pt}))
    v(if review {27.7pt}else{10.8pt}); centered([专业学位硕士学位论文],36pt,weight:"bold")
    let title=centered(meta.title,22pt,weight:"bold")
    let squeeze=context {let h=measure(title,width:160mm).height;v(calc.max(32pt,(if review {79.3pt}else{75.7pt}) - calc.max(0pt,h - 80pt)*.5))}
    squeeze;title
    if g("subtitle") != "" { v(7pt); centered([——#g("subtitle")],16pt) }
    v(1fr)
    let fields=(
      ([作　者　姓　名],if blind {""}else{author}),([学　位　类　别],g("degree_category")),
      ([指　导　教　师],if blind {""}else{g("adviser")}),
      ([],if blind {""}else{g("second_adviser")}),
      ([所　在　学　院],g("department_label",default:g("school"))),
      ([论文提交日期],g("submitted")),
    ).filter(pair=>pair.last()!="")
    if fields.len()>0 {
      align(center,block(width:if review {329pt}else{340pt},text(size:16pt,
        grid(columns:(120pt,1fr),row-gutter:if review {14.5pt}else{17.4pt},..fields.flatten()))))
    }
    context {
      let reserve=if blind {149pt} else if review {if g("second_adviser")=="" {115pt}else{84pt}} else {if g("second_adviser")=="" {104pt}else{74pt}}
      v(calc.max(18pt,reserve - calc.max(0pt,measure(title,width:160mm).height - 80pt)*.55))
    }
  }); blank()
  if not review {
    side({
      set par(first-line-indent:0pt,justify:false)
      set text(font:latin-serif,lang:"en",size:15pt)
      v(70.4pt); centered(g("title_en",default:meta.title),18pt,font:latin-serif,weight:"bold")
      v(80pt); centered([A Dissertation Submitted for the Degree of Master],14pt,font:latin-serif)
      v(105pt)
      align(center,block(width:201pt,{
        entry([Candidate: ],g("author_en"));if g("author_en")!="" and g("adviser_en")!="" {v(12pt)}
        entry([Supervisor: ],g("adviser_en"))
        if g("second_adviser_en")!="" {linebreak();g("second_adviser_en")}
      }))
      v(1fr);centered([South China University of Technology],15pt,font:latin-serif)
      v(11pt);centered([Guangzhou, China],15pt,font:latin-serif);v(67pt)
    }); blank()
    side({
      set par(first-line-indent:0pt,justify:false)
      v(22.7pt); text(size:14pt,grid(columns:(1fr,1fr),row-gutter:15.8pt,entry([分类号：],g("classification")),[学校代号：10561],entry([学　号：],g("student_id")),if g("archive_classification")=="" {[]}else{[#g("archive_classification")★#g("archive_term")]}))
      v(77pt); centered(full,18pt,weight:"bold")
      v(82.3pt);centered(meta.title,24pt,weight:"bold")
      if g("subtitle") != "" {v(8pt);centered([——#g("subtitle")],16pt)}
      v(1fr)
      text(size:10.5pt,grid(columns:(1fr,1fr),row-gutter:23pt,
        [作者姓名：#author],[指导教师姓名、职称：#g("adviser") #if g("second_adviser")!="" { [#linebreak()#g("second_adviser")] }],
        entry([申请学位级别：],g("degree")),entry([学科专业名称：],g("major")),
        entry([研究方向：],g("direction")),[],
        entry([论文提交日期：],g("submitted")),entry([论文答辩日期：],g("defence_date")),
        [学位授予单位：华南理工大学],entry([学位授予日期：],g("award_date"))))
      if g("chair")!="" or g("committee")!="" or "committee" in slots {
        v(10pt)
        text(size:10.5pt,stack(dir:ttb,spacing:9pt,[答辩委员会成员：],[主席：#g("chair")],[委员：#g("committee")]))
        named-slot("committee")
      }
      v(102pt)
    }); blank()
    if g("declaration") != "" {
      oni-embed-pdf-pages(g("declaration"),pages:range(1, calc.max(1, calc.floor(g("declaration_pages", default: 1))) + 1))
    } else {
      side({
        set text(size:14pt)
        set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
        v(53pt);centered([华南理工大学],22pt,weight:"bold")
        v(16pt);centered([学位论文原创性声明],22pt,weight:"bold")
        v(19pt)
        [本人郑重声明：所呈交的论文是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果作品。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果由本人承担。]
        v(14pt);[作者签名：　　　　　　　 日期：　　 年　 月　 日]
        v(23pt);centered([学位论文版权使用授权书],22pt,weight:"bold");v(15pt)
        [本学位论文作者完全了解学校有关保留、使用学位论文的规定，即：研究生在校攻读学位期间论文工作的知识产权单位属华南理工大学。学校有权保存并向国家有关部门或机构送交论文的复印件和电子版，允许学位论文被查阅（除在保密期内的保密论文外）；学校可以公布学位论文的全部或部分内容，可以允许采用影印、缩印或其它复制手段保存、汇编学位论文。本人电子文档的内容和纸质论文的内容相一致。]
        [本学位论文属于：]
        [□保密（校保密委员会审定为涉密学位论文时间：　　 年　 月　 日），于　　 年　 月　 日解密后适用本授权书。]
        [□不保密，同意在校园网上发布，供校内师生和与学校有共享协议的单位浏览；同意将本人学位论文编入有关数据库进行检索，传播学位论文的全部或部分内容。]
        [（请在以上相应方框内打“√”）]
        v(9pt)
        set par(first-line-indent:0pt,justify:false)
        [作者签名：　　　　　　　　　日期：] 
        parbreak()
        [指导教师签名：　　　　　　　日期：]
        parbreak()
        [作者联系电话：　　　　　　　电子邮箱：]
        parbreak()
        [联系地址（含邮编）：]
      })
    };blank()
  }
  show heading: set text(font:hei,size:12pt)
  show heading: set par(first-line-indent:0pt,justify:false,leading:0pt)
  show heading: set block(above:0.5em,below:0.5em,sticky:true)
  show heading.where(level:1): set text(size:18pt)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set text(size:15pt)
  show heading.where(level:3): set text(size:14pt)
  let folio(fmt) = context align(center,text(size:10.5pt,counter(page).display(fmt)))
  let section(c,b,listed:true) = {pagebreak(weak:true);heading(c,numbering:none,outlined:listed);b}
  let keywords(word, values, sep) = if values.len()>0 {
    v(18pt); block({set par(first-line-indent:0pt);text(word,font:hei,weight:"bold");h(0.4em);values.join(sep)})
  }
  set page(paper:"a4",margin:25mm,numbering:"I",header:none,footer-descent:7mm,footer:folio("I"))
  counter(page).update(1)
  if "abstract" in slots { section([摘　要],{v(12pt);slots.abstract;keywords([关键词：],meta.keywords_list,"；")}) }
  if "abstract-en" in slots { section(g("program_abstract_title",default:if review {[Abstract]}else{[ABSTRACT]}),{
    set text(font:latin-serif,lang:"en")
    v(12pt);slots.at("abstract-en");keywords(g("program_keyword_label",default:[Keywords:]),meta.keywords_en_list,"; ")
  }) }
  let body-items=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let toc-needed=body-items.any(x=>x.func()==heading and x.at("outlined",default:true)) or ("abstract","abstract-en","conclusions","appendix","figures-list","symbols","acknowledgements","publications","anonymous-results","research-outcomes","research-outcomes-blind").any(k=>slots.at(k,default:none) not in (none,[])) or slots.bib_entries.len()>0
  if toc-needed{section([目　录],outline(depth:3,title:none,indent:1em),listed:false)}
  if g("automatic_lists")==true {
    context if query(figure.where(kind:image)).len()>0{section([插图清单],outline(target:figure.where(kind:image),title:none))}
    context if query(figure.where(kind:table)).len()>0{section([表格清单],outline(target:figure.where(kind:table),title:none))}
  } else if "figures-list" in slots {section([图表清单],slots.at("figures-list"))}
  if "symbols" in slots {section([主要符号表],slots.symbols)}
  pagebreak(weak:true)
  let tick(label) = [#metadata(label) <scut-running>]
  let running = context {
    let p=here().page()
    if query(<scut-no-header>).any(t=>t.location().page()<=p) { return }
    let headings=query(<scut-running>).filter(t=>t.location().page()<=p)
    if headings.len()>0 {
      centered(if calc.odd(counter(page).get().first()) {headings.last().value} else {full},10.5pt,font:zh-serif)
      v(4.8mm);line(length:100%,stroke:1.5pt)
    }
  }
  set page(numbering:"1",footer:folio("1"),header:running,header-ascent:0mm)
  counter(page).update(1);counter(heading).update(0)
  let plain(c) = if c.func()==text {c.at("text",default:"")} else {c.at("children",default:()).fold("",(a,b)=>a+plain(b))}
  let info(c) = g("caption_details",default:(:)).at(plain(c),default:(:))
  show figure.caption: cap => {
    let source=info(cap.body).at("source",default:"")
    if source=="" {cap}
    else {align(center,[#cap.supplement #context cap.counter.display(cap.numbering)#h(.5em)#cap.body#super(source)])}
  }
  show figure.where(kind:image): fig => {
    show regex("\\([a-z]\\)"): m => m.text.slice(1)
    let notes=if fig.caption==none {()}else{info(fig.caption.body).at("notes",default:())}
    if notes.len()==0 {fig}
    else {
      show image: pic => {pic;v(3pt);align(center,text(size:10.5pt,notes.join("；")))}
      fig
    }
  }
  show figure.caption: set text(size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:2pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show table: set text(size:10.5pt)
  show table: set par(first-line-indent:0pt)
  set table(stroke:none,align:center+horizon)
  show figure.where(kind:table): fig => {
    show table: t => {
      let h=t.children.first()
      if h.func()==table.header and fig.numbering!=none and fig.caption!=none and not t.children.any(x=>x.func()==table.hline) {
        let cont=context if here().page()>fig.location().page() {
          let n=counter(figure.where(kind:table)).at(fig.location()).first()
          block(above:0pt,below:0pt,inset:(bottom:6pt),centered([表 #numbering(fig.numbering,n) #fig.caption.body（续）],10.5pt,font:zh-serif))
        }
        let units=if fig.caption==none {""}else{info(fig.caption.body).at("units",default:"")}
        let unitrow=if units=="" {()}else{(table.cell(colspan:t.columns.len(),align:right,inset:(right:4pt,top:2pt,bottom:2pt),[(#units)]),)}
        table(columns:t.columns,align:t.align,table.header(table.cell(colspan:t.columns.len(),inset:0pt,cont),
          ..unitrow,table.hline(stroke:1pt),..h.children,table.hline(stroke:.6pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    };fig
  }
  show link: it => {
    show super: mark => {
      let lift=if g("inline_citations")==true {0pt}else{-5.4pt}
      box(inset:(x:1.8pt),text(mark.body,size:12pt,baseline:lift,font:latin-serif))
    }
    it
  }
  set footnote(numbering:n=>[注#n])
  let is-end=g("endnotes")==true
  let en-counter=counter("scut-endnote")
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt) if is-end
  show footnote.entry: note => if is-end {[]} else {note}
  show footnote: note => if not is-end {note} else {
    en-counter.step()
    context {
      let n=en-counter.get().first()
      [#metadata((n,note.body)) <scut-note-source>]
      link(label("scut-note-end-"+str(n)),super([注#n]))
    }
  }
  let endnote-section = context {
    let items=query(<scut-note-source>)
    if items.len()>0 {
      pagebreak(weak:true)
      heading(numbering:none,[注释])
      for q in items {
        let (n, b)=q.value
        [#metadata(n) #label("scut-note-end-"+str(n))]
        block({set par(first-line-indent:0pt);link(q.location(),[注#n]);h(1em);b})
      }
    }
  }
  let body-section(c,b,source:none) = {pagebreak(weak:true);tick(c);v(9pt);rehead(source,c);b}
  let layout(doc, app:false) = {
    let humanity=g("humanities")==true and not app
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let lvl1(x)=x.func()==heading and x.depth==1 and x.at("outlined",default:true)
    let put(run,i) = {
      let f(n)=numbering(if app{"A-1"}else{"1-1"},i,n)
      set heading(numbering:(..a)=>{
        let suffix=a.pos().slice(1)
        if humanity and suffix.len()==1 { [（#numbering("一",suffix.last())）] }
        else if humanity and suffix.len()>1 { [#suffix.last()、] }
        else { numbering(if app{"A.1"}else{"1.1"},i,..suffix) }
      })
      show figure.where(kind:image):set figure(numbering:f,supplement:[图])
      show figure.where(kind:table):set figure(numbering:f,supplement:[表])
      set math.equation(numbering:n => [(#f(n))],supplement:[式])
      run.join()
    }
    let run=();let i=0
    if not items.any(lvl1) and app { tick([附录 A]);heading(numbering:none,[附录 A]);counter(heading).update((1,0));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0) }
    let first=if app{items.position(lvl1)}else{none}
    for (idx,x) in items.enumerate() {
      if first!=none and idx < first{continue}
      if lvl1(x) {
        put(run,calc.max(1,i));run=()
        let concluding=not app and plain(x.body)=="结论"
        if not concluding {i+=1}
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        if app and idx==first {
          let prefix=items.slice(0,idx)
          let title=[附录 #numbering("A",i)　#x.body]
          pagebreak(weak:true);tick(title);v(9pt)
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          counter(heading).update(i - 1);let h=heading(x.body,numbering:k=>[附录 #numbering("A",k)],supplement:[节]);let tag=x.at("label",default:none);if tag==none{h}else{[#h#tag]};counter(heading).update((i,0));put(prefix,i)
        }else{if app{pagebreak(weak:true);tick([附录 #numbering("A",i)　#x.body]);v(9pt);counter(heading).update(i - 1);{let h=heading(x.body,numbering:k=>[附录 #numbering("A",k)],supplement:[节]);let tag=x.at("label",default:none);if tag==none{h}else{[#h#tag]}}}else{body-section(if concluding {x.body} else if app {[附录 #numbering("A",i)　#x.body]} else if humanity {[#numbering("一",i)、#x.body]} else {[第#numbering("一",i)#[]章　#x.body]},[],source:x)}}
        if not concluding {counter(heading).update((i,0))}
      } else {run.push(x)}
    }
    put(run,calc.max(1,i))
  }
  layout(slots.body)
  if "conclusions" in slots {body-section([结论],slots.conclusions)}
  if is-end { endnote-section }
  if not review and ((slots.bibliography != none and slots.bibliography != []) or "appendix" in slots or "publications" in slots or "acknowledgements" in slots) {
    pagebreak(weak:true)
    [#metadata(none) <scut-no-header>]
  }
  if slots.bibliography != none and slots.bibliography != [] {body-section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt))}
  if "appendix" in slots {pagebreak(weak:true);layout(slots.appendix,app:true)}
  let outcomes = g(if blind {"blind_outcome_rows"}else{"named_outcome_rows"},default:())
  let extra = if blind {"anonymous-results"}else{"publications"}
  let papers = if blind {"research-outcomes-blind"}else{"research-outcomes"}
  if outcomes.len()>0 or papers in slots or extra in slots {
    body-section([攻读硕士学位期间取得的研究成果],{
      [一、与学位论文相关的论文发表、录用、投稿或拟投稿情况]
      v(7pt)
      if outcomes.len()>0 {
        let keys=if blind {("venue","author_order","year","part","index")}else{("authors","title","venue","volume_date_pages","part","index")}
        let columns=if blind {(9mm,2fr,1fr,1fr,1.25fr,1fr)}else{(8mm,1.2fr,1.7fr,1.4fr,1.35fr,1.2fr,1fr)}
        let labels=if blind {([期刊／会议],[作者位次],[年份],[相关章节],[索引])}else{([全体作者],[题目],[刊物及级别],[卷期、年月、页码],[相关章节],[索引])}
        table(columns:columns,stroke:.45pt,table.header([序号],..labels),..outcomes.enumerate().map(((i,r))=>(str(i+1),..keys.map(k=>r.at(k,default:"")))).flatten())
      }
      if papers in slots {slots.at(papers)}
      if extra in slots {v(12pt);[二、与学位内容相关的其他成果];v(5pt);slots.at(extra)}
    })
  }
  if not review and "acknowledgements" in slots {body-section([致谢],slots.acknowledgements)}
  if not review {
    if g("resolution")!="" {oni-embed-pdf-pages(g("resolution"),pages:range(1, calc.max(1, calc.floor(g("resolution_pages", default: 1))) + 1))}
    if g("secret_form")!="" {oni-embed-pdf-pages(g("secret_form"),pages:range(1, calc.max(1, calc.floor(g("secret_form_pages", default: 1))) + 1))}
  }
}
