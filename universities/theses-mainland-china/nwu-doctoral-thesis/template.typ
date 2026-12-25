#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let priv(k)=if blind{""}else{g(k)}
  let bodyface=latin-serif+zh-serif
  let hei=zh-strong
  let geo=(paper:"a4",margin:(left:30mm,right:20mm,top:25mm,bottom:25mm))
  let hard()=pagebreak(weak:true)
  let cover(c)=page(..geo,header:none,footer:none,numbering:none,c)
  let parts(x)=if x.func()==[].func(){x.children}else{(x,)}
  let plain(x)=if x.has("text"){str(x.text)}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  let title(c,size:16pt,font:hei,w:"bold")=align(center,block(sticky:true,{set par(first-line-indent:0pt,leading:size*.26,spacing:size*.26,justify:false);text(c,font:font,size:size,weight:w)}))
  let line-field(label,value)=block(width:100%,{set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false);[#label#value]})
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:bodyface,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  cover({
    set text(size:14pt);set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    grid(columns:(1fr,1fr),row-gutter:13pt,column-gutter:16pt,line-field([分类号：],g("classification")),line-field([学校代码：],[10697]),
      line-field([密　级：],if g("secrecy")==""{[公开]}else{g("secrecy")}),line-field([学　　号：],priv("student_id")))
    v(8mm);align(center,image("assets/nwu-wordmark.png",width:127mm,height:35mm,fit:"contain"));v(11mm)
    title([博 士 学 位 论 文],size:26pt,font:bodyface)
    v(11pt);title([DOCTORAL DISSERTATION],size:16pt,font:bodyface)
    v(16mm);align(center,block(width:143mm,{
      let n=calc.max(1,calc.min(3,calc.ceil(meta.title.clusters().len()/22)))
      let gs=meta.title.clusters()
      if gs.len() > 20 and gs.len() < 60 and gs.filter(q => q >= "一" and q <= "龿").len()*2 > gs.len(){
        let count=int(calc.ceil(gs.len()/n))
        for i in range(0,gs.len(),step:count){block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),title(gs.slice(i,calc.min(gs.len(),i+count)).join(),size:18pt,font:bodyface));v(5pt)}
      }else{block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),title(meta.title,size:18pt,font:bodyface))}
    }))
    v(1fr)
    grid(columns:(1fr,1fr),row-gutter:8pt,column-gutter:16pt,line-field([作　者：],names.join("、")),line-field([指导老师：],priv("advisor")),
      line-field([学科名称：],g("major")),line-field([研究方向：],g("direction")))
    v(14mm);title([西北大学学位评定委员会],size:16pt,font:bodyface,w:"regular");v(8mm)
    title(g("date_zh"),size:16pt,font:bodyface,w:"regular");v(9mm)
  })
  if g("title_en")!=""{
    cover({
      v(19mm);title(g("title_en"),size:22pt,font:latin-serif)
      v(24mm);title([A dissertation submitted to#linebreak()Northwest University#linebreak()in partial fulfillment of the requirements#linebreak()for the degree of Doctor#(if g("major_en")!=""{[#linebreak()in #g("major_en")]}else{[]})],size:16pt,font:latin-serif,w:"regular")
      v(1fr);title([By#linebreak()#priv("name_en")#linebreak()Supervisor: #priv("advisor_en")#linebreak()#g("date_en")],size:16pt,font:latin-serif,w:"regular");v(17mm)
    })
  }
  {
    if not blind and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{cover({
      set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
      title([西北大学学位论文知识产权声明书]);v(12pt)
      par([本人完全了解西北大学关于收集、保存、使用学位论文的规定。学校有权保留并向国家有关部门或机构送交论文的复印件和电子版。本人允许论文被查阅和借阅。本人授权西北大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。同时授权中国科学技术信息研究所等机构将本学位论文收录到《中国学位论文全文数据库》或其它相关数据库。])
      par([保密论文待解密后适用本声明。]);v(10pt)
      grid(columns:(1fr,1fr),column-gutter:10mm,[学位论文作者签名：#linebreak()　　　年　月　日],[指导教师签名：#linebreak()　　　年　月　日])
      v(26pt);line(length:100%,stroke:(dash:"dashed",thickness:.5pt));v(15pt)
      title([西北大学学位论文独创性声明]);v(12pt)
      par([本人声明：所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，本论文不包含其他人已经发表或撰写过的研究成果，也不包含为获得西北大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。])
      v(12pt);align(right,[学位论文作者签名：　　　　　　 年　月　日])
    })}
  }
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let fol(f)=context align(center,text(counter(page).display(f),size:10.5pt))
  set page(..geo,header:none,footer:fol("i"),footer-descent:4mm,numbering:"i")
  counter(page).update(1)
  let abstract(label,c,keys,en:false)={
    title(label);v(8pt);c
    if keys.len()>0{v(6pt);block({set par(first-line-indent:0pt);[ #text(if en{[Key words: ]}else{[关键词：]},font:hei,weight:"bold")#keys.join(if en{", "}else{"，"})]})}
    hard()
  }
  if "abstract" in slots{abstract([中文摘要],slots.abstract,meta.keywords_list)}
  if "abstract-en" in slots{abstract([英文摘要],slots.at("abstract-en"),meta.keywords_en_list,en:true)}
  let app=counter("nwu-app")
  let chapt=counter("nwu-main-chapter")
  let chapter(x)=x.func()==heading and x.depth==1
  let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  set heading(numbering:(..nn)=>{let n=nn.pos();if n.len()==1{[第#numbering("一",n.first())章]}else{numbering("1.1",..n)}})
  show heading:it=>context{
    let size=(16pt,14pt,12pt,12pt).at(it.level - 1,default:12pt)
    let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.6em)]}
    set text(font:hei,size:size,weight:"bold")
    set par(first-line-indent:0pt,leading:size*.25,spacing:size*.25,justify:false)
    align(if it.level==1{center}else{left},block(sticky:true,above:size*.5,below:size*.5,n+it.body))
  }
  title([目　录],size:18pt)
  show outline.entry:it=>link(it.element.location(),block(above:6pt,below:6pt,{
    set text(size:12pt,font:if it.level==1{hei}else{bodyface});set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    pad(left:(it.level - 1)*1em,[#it.prefix()#h(.35em)#it.body()#box(width:1fr,repeat[.])#it.page()])
  }))
  outline(title:none,depth:3)
  hard()
  let running()=context{
    let first=query(<nwu-main>).first(default:none)
    let n=if first==none{1}else{here().page() - first.location().page() + 1}
    let head=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).last(default:none)
    if not blind{align(center,text(if calc.even(n){[西北大学博士学位论文]}else if head==none{[]}else if head.numbering==none{head.body}else{[#numbering(head.numbering,..counter(heading).at(head.location()))#h(.5em)#head.body]},size:9pt))}
  }
  set page(..geo,header:running(),header-ascent:5mm,footer:fol("1"),footer-descent:4mm,numbering:"1")
  counter(page).update(1);[#metadata(none)<nwu-main>]
  set figure.caption(separator:h(.55em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:bodyface,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:bodyface,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let hdr=it.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let n=hdr.children.len()
        let continued=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page(){
          let i=counter(figure.where(kind:table)).at(f.location()).first()
          align(center,text(size:10.5pt,weight:"bold",[表#i （续）]));v(5pt,weak:false)
        })
        table(columns:it.columns,rows:it.rows,inset:it.inset,align:it.align,stroke:none,
          table.header(continued,table.hline(stroke:.85pt),..hdr.children,table.hline(stroke:.55pt)),..it.children.slice(1),table.hline(stroke:.85pt))
      }else{it}
    }
    f
  }
  show math.equation.where(block:true):set math.equation(numbering:n=>{
    let a=app.get().first();let ch=calc.max(1,chapt.get().first())
    if a>0{[(#numbering("A",a)#n)]}else{[(#numbering("1.1",ch,n))]}
  },number-align:right)
  set footnote(numbering:n=>[注#n])
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let seen=false
  for x in parts(slots.body){
    if chapter(x){
      if seen{hard()};seen=true
      chapt.step();counter(math.equation).update(0)
      if ("结论","总　结","总结").contains(plain(x.body)){{set heading(numbering:none);x}}else{x}
    }else{x}
  }
  let section(h,c)={hard();heading(h,numbering:none);c}
  if "conclusion" in slots{let section-content=slots.conclusion
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      hard();
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
      }
    } else { section([结论],slots.conclusion) }}
  if "bibliography" in slots and slots.bibliography!=none{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt))
  }
  if "appendix" in slots{
    let items=parts(slots.appendix)
    if not items.any(chapter){app.update(1);counter(math.equation).update(0);section([附录 A],items.join())}
    else{
      let k=items.position(chapter)
      let prefix=items.slice(0,k)
      let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
      let i=0
      for x in anchor+(items.at(k),)+prefix+items.slice(k+1){
        if chapter(x){i+=1;hard();app.update(i);counter(math.equation).update(0);counter(heading).update((i,0));original-heading(x,[附录 #numbering("A",i) #x.body])}
        else if x.func()==heading{{set heading(numbering:"A.1");x}}
        else{x}
      }
    }
  }
  let results=slots.at(if blind{"publications-blind"}else{"publications"},default:none)
  if results!=none{section([攻读博士学位期间取得的研究成果],results)}
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
  if not blind and "biography" in slots{section([作者简介],slots.biography)}
}
