#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context{
  show:oni-academic-defaults
  let b=meta.is_blind
  let f(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let phd=f("degree_type") in ("学术博士","专业博士")
  let pro=f("degree_type") in ("专业硕士","专业博士")
  let deg=if phd{"博士"}else{"硕士"}
  let edeg=if phd{"Doctor"}else{"Master"}
  let hd=if f("degree_name")!="" and pro{f("degree_name")+"学位论文"}else{deg+"学位论文"}
  let authors=if b{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let cn=zh-serif
  let hei=zh-sans
  let la=latin-serif
  let chapter-equations=meta.at("chapter_equations",default:true)==true
  let x=if f("binding_margin")==true{25mm}else{20mm}
  let geo=(paper:"a4",margin:(x:x,y:20mm))
  let bare(c)=page(paper:"a4",margin:20mm,numbering:none,header:none,footer:none,c)
  let br()=pagebreak(weak:true)
  let tit=meta.title
  let etit=if f("title_en")!=""{f("title_en")}else{tit}
  let full-title=if f("subtitle")==""{tit}else{[#tit#linebreak() ——#f("subtitle")]}
  let c(t,n:16pt,font:cn,w:"regular",aligning:center)=align(aligning,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    text(t,size:n,font:font,weight:w)
  })
  let label-row(k,v)=if v!=""{[#k：#v]}
  let rr(k,v)=if v!=""{block(above:4pt,below:4pt,label-row(k,v))}
  set document(title:tit,author:names)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt)
  if not b and f("cover_pdf")!=""{oni-embed-pdf-pages(f("cover_pdf"))}
  else{
    page(width:440mm,height:297mm,margin:0pt,header:none,footer:none,numbering:none,{
      place(top+left,dx:26.46mm,dy:37.65mm,image("assets/inner-backdrop.jpg",alt:"东南大学内封底图，校园建筑剪影与版面装饰线",width:164.7mm))
      if not pro{
        if phd{place(top+left,dx:239.7mm,dy:2.9mm,image("assets/phd-layout.jpg",alt:"东南大学博士学位论文，校园建筑剪影",width:181.5mm))}
        else{place(top+left,dx:225.35mm,dy:7.45mm,image("assets/ms-layout.jpg",alt:"东南大学硕士学位论文，校园建筑剪影",width:204mm))}
      }else{
        place(top+left,dx:if phd{239mm}else{239.7mm},dy:if phd{5mm}else{17mm},image("assets/pro-layout.jpg",alt:"东南大学校名，校园建筑剪影",width:181mm))
        place(top+left,dx:251mm,dy:if phd{112mm}else{121mm},block(width:150mm,c(hd,n:36pt,w:"bold")))
      }
      place(top+left,dx:387.7mm,dy:18.94mm,image("assets/seal.jpg",alt:"东南大学校徽",width:19.72mm))
      // The printed cover spans back, spine and front. Art stays fixed; all editable front matter flows.
      grid(columns:(209mm,14mm,217mm),align:top+left,[],
        block(width:100%,inset:(top:32mm,x:2mm),{
          let spine=f("spine_title")
          if spine!=""{
            for ch in spine.clusters(){c(ch,n:9pt)}
          }
          if not b and f("spine_author")!=""{v(16pt);for ch in f("spine_author").clusters(){c(ch,n:9pt)}}
          v(26pt);for ch in "东南大学".clusters(){c(ch,n:9pt)}
        }),
        block(width:100%,inset:(left:24mm,right:27mm,top:29mm,bottom:9mm),{
          set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
          set text(size:9pt)
          for (k,val) in (([学校代码],[10286]),([分类号],f("classification")),([密　级],f("access")),([U D C],f("udc")),([学　号],if b{""}else{f("student_id")})){
            [#k：#if val==""{underline(h(7mm))}else{val}]
            v(17pt)
          }
          let title-block=c(full-title,n:26pt)
          let extra=calc.max(0pt,measure(title-block,width:166mm).height - 26pt)/2
          v(calc.max(200pt,(if phd{248pt}else{263pt}) - extra))
          title-block
          v(35pt)
          {
            set text(size:18pt)
            if not b{rr([研究生姓名],names.join("、"));rr([导师姓名],f("supervisor"));rr([第二导师],f("second_supervisor"))}
          }
          v(15pt)
          set text(size:12pt)
          grid(columns:(1fr,1fr),row-gutter:7pt,column-gutter:8pt,
            [申请学位类别：#f("degree_name")],[学位授予单位：东南大学],
            [一级学科名称：#f("discipline")],[论文答辩日期：#f("defense_date")],
            [指导教师职称：#if not b{f("supervisor_rank")}],[授予学位日期：#f("award_date")],
            [答辩委员会主席：#if not b{f("chair")}],[论文评阅人：#if b{[盲审]}else{f("reviewers")}])
        }),
      )
    })
  }
  bare({
    v(28mm);c(image("assets/wordmark.png",alt:"东南大学校名",width:49mm));v(27pt)
    c(hd,n:36pt,w:"bold");v(93pt);c(full-title,n:22pt,w:"bold")
    v(57pt)
    if f("major")!=""{c([专业名称：#f("major")],n:16pt,w:"bold")}
    if not b and names.len()>0{v(13pt);c([研究生姓名：#names.join("、")],n:16pt,w:"bold")}
    if not b and f("supervisor")!=""{v(13pt);c([导师姓名：#f("supervisor")],n:16pt,w:"bold")}
    if not b and f("second_supervisor")!=""{v(13pt);c([第二导师：#f("second_supervisor")],n:16pt,w:"bold")}
    if not b and f("funding")!=""{v(1fr);c(f("funding"),n:10.5pt,aligning:left)}
  })
  bare({
    v(49pt);c(etit,n:24pt,font:la);v(46pt)
    let q(t,n:15pt)=c(t,n:n,font:la)
    q(if phd{[A Dissertation Submitted to]}else{[A Thesis Submitted to]})
    v(8pt);q([Southeast University]);v(12pt)
    q([For the #if pro{[Professional]}else{[Academic]} Degree of #edeg#if f("degree_field_en")!=""{[ of #f("degree_field_en")]}])
    if not b{
      let en=f("author_en")
      if en!="" or names.len()>0{v(55pt);q([BY],n:16pt);v(8pt);q(if en==""{names.join("、")}else{en},n:16pt)}
      if f("supervisor_en")!=""{v(20pt);q([Supervised by],n:16pt);v(8pt);q(f("supervisor_en"),n:16pt)}
      if f("second_supervisor_en")!=""{v(8pt);q([and],n:16pt);v(8pt);q(f("second_supervisor_en"),n:16pt)}
    }
    v(45pt)
    if f("school_en")!=""{q(f("school_en"));v(8pt)}
    q([Southeast University],n:16pt)
    if f("date_en")!=""{v(8pt);q(f("date_en"))}
  })
  if not b and f("signed_declarations_pdf")!=""{oni-embed-pdf-pages(f("signed_declarations_pdf"))}
  else{page(paper:"a4",margin:0pt,header:none,footer:none,image("assets/unsigned-declarations.svg",alt:"东南大学学位论文独创性声明。本人声明所呈交的学位论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得东南大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。研究生签名、日期。\n东南大学学位论文使用授权声明。东南大学、中国科学技术信息研究所、国家图书馆、《中国学术期刊（光盘版）》电子杂志社有限公司、万方数据电子出版社、北京万方数据股份有限公司有权保留本人所送交学位论文的复印件和电子文档，可以采用影印、缩印或其他复制手段保存论文。本人电子文档的内容和纸质论文的内容相一致。除在保密期内的保密论文外，允许论文被查阅和借阅，可以公布（包括以电子信息形式刊登）论文的全部内容或中、英文摘要等部分内容。论文的公布（包括以电子信息形式刊登）授权东南大学研究生院办理。研究生签名、导师签名、日期。",width:210mm,height:297mm,fit:"stretch"))}
  let fol(pat)=context c(counter(page).display(pat),n:10.5pt)
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{[第#numbering("一",n.first())章]}
    else if f("humanities")==true and n.len()==2{[第#numbering("一",n.last())节]}
    else{numbering("1.1",..n)}
  }
  let hline(it)=if it.numbering==none{it.body}else{
    [#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)#it.body]
  }
  set page(..geo,numbering:none,header:none,footer:fol("I"),footer-descent:5mm)
  counter(page).update(1)
  let abs(title,label,kw,t,en:false)={
    c(if en{etit}else{tit},n:22pt,w:"regular",font:if en{la}else{cn});v(12pt)
    if not b{
      c(if en{f("author_en")}else{names.join("、")},n:12pt)
      if (if en{f("supervisor_en")}else{f("supervisor")})!=""{
        c(if en{[Supervisor: #f("supervisor_en")]}else{[导师：#f("supervisor")]},n:12pt)
      }
    }
    c(if en{[Southeast University]}else{[东南大学]},n:12pt)
    v(9pt)
    heading(title,numbering:none)
    t
    if kw.len()>0{block(above:7pt,{set par(first-line-indent:0pt);[#strong(label)#kw.join(if en{"; "}else{"；"})]})}
    br()
  }
  show heading:x=>context{
    let l=x.level
    let size=if l==1{16pt}else if l==2{14pt}else{12pt}
    block(width:100%,above:if l==1{15pt}else{9pt},below:if l==1{10pt}else{6pt},sticky:true,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      align(if l==1{center}else{left},text(hline(x),font:if l==2{cn}else{hei},size:size,weight:"bold"))
    })
  }
  if "abstract" in slots{abs([中文摘要],[关键词：],meta.keywords_list,slots.abstract)}
  if "abstract-en" in slots{abs([Abstract],[Keywords: ],meta.keywords_en_list,slots.at("abstract-en"),en:true)}
  heading([目　录],numbering:none,outlined:false)
  context{
    let body-pos=query(<seu-body-start>).first().location()
    for h in query(heading).filter(z=>z.outlined and z.level<=3){
      let loc=h.location()
      let p=counter(page).at(loc).first()
      let pn=if loc.page() < body-pos.page(){numbering("I",p)}else{str(p)}
      block(inset:(left:(h.level - 1)*1em),{
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
        link(loc,[#hline(h)#box(width:1fr,repeat([·],gap:2pt))#pn])
      })
    }
  }
  if "abbreviations" in slots{br();heading([符号、变量、缩略词注释表],numbering:none);s("abbreviations")}
  br()
  let running=context{
    let physical=here().page()
    let start=query(<seu-body-start>).first().location().page()
    let folio=physical - start + 1
    let headings=query(heading.where(level:1)).filter(z=>z.location().page()>=start and z.location().page()<=physical)
    let last=headings.last(default:none)
    c(if calc.even(folio){[#("东南大学"+deg+"学位论文")]}else{if last==none{[]}else{hline(last)}},n:9pt)
  }
  set page(..geo,numbering:none,header:running,header-ascent:5mm,footer:fol("1"),footer-descent:5mm)
  counter(page).update(1);counter(heading).update(0);[#metadata(none)<seu-body-start>]
  set heading(numbering:hnum)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt,font:cn)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  set figure.caption(separator:h(1em))
  show table:set text(size:if f("small_tables")==true{9pt}else{12pt})
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show math.equation.where(block:true):it=>block(width:100%,inset:(left:48pt),align(left,it))
  let chunks(src,appendix:false)={
    let render(xs)=if xs.len()>0{context{
      let k=counter(heading).get().first()
      let n(i)=if k==0 or f("global_figures")==true{str(i)}else{numbering(if appendix{"A-1"}else{"1-1"},k,i)}
      show figure.where(kind:image):set figure(supplement:[图],numbering:n)
      show figure.where(kind:table):set figure(supplement:[表],numbering:n)
      let en(i)=if k==0 or not chapter-equations{str(i)}else{numbering(if appendix{"A.1"}else{"1.1"},k,i)}
      set math.equation(supplement:[式],numbering:i=>[(#en(i))],number-align:right)
      xs.join()
    }}
    let xs=()
    for t in src.at("children",default:(src,)){
      if t.func()==heading and t.at("depth",default:1)==1 and t.at("outlined",default:true){
        render(xs);xs=()
        context if counter(heading).get().first()>0{br()}
        if f("global_figures")!=true{
          counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
        }
        if chapter-equations{counter(math.equation).update(0)}
        t
      }else{xs.push(t)}
    }
    render(xs)
  }
  chunks(slots.body)
  let sec(title,v)={br();heading(title,numbering:none);v}
  if not b and "acknowledgements" in slots{sec([致谢],slots.acknowledgements)}
  if slots.at("bibliography",default:none) not in (none,[]){sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:5pt,entry-spacing:5pt,hanging-indent:20pt))}
  if "appendix" in slots{
    sec([附录],{
      counter(heading).update(0);set heading(numbering:"A.1")
      chunks(slots.appendix,appendix:true)
    })
  }
  if "index" in slots{sec([索引],s("index"))}
  if not b and "author-bio" in slots{sec([作者简介],s("author-bio"))}
  if not b and "research-outputs" in slots{sec([在学期间取得的学术成果],s("research-outputs"))}
  if b and "research-outputs-blind" in slots{sec([在学期间取得的学术成果],s("research-outputs-blind"))}
  if not b and "postscript" in slots{sec([后记],s("postscript"))}
  if not b and f("committee_pdf")!=""{oni-embed-pdf-pages(f("committee_pdf"))}
  else if not b and f("committee_members")!=""{
    br()
    heading([毕业／学位论文答辩委员会名单],numbering:none,outlined:false)
    let rows=f("committee_members").split("\n").filter(x=>x!="").map(x=>x.split("|"))
    block(width:100%,{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      let card=(
        ([毕业／学位论文题目],tit),([作　者],names.join("、")),([专　业],f("major")),
        ([研究方向],f("research_direction")),([导　师],f("supervisor")),
      )
      table(columns:(100pt,1fr),stroke:.5pt,inset:6pt,..card.flatten())
      table(columns:(1.1fr,1fr,1.2fr,1.4fr),stroke:.5pt,inset:6pt,
        table.header([姓　名],[职　称],[学科专业],[工作单位]),
        ..rows.map(r=>(
          [#r.at(0,default:"")#if r.at(4,default:"")!=""{[（#r.at(4)）]}],
          r.at(1,default:""),r.at(2,default:""),r.at(3,default:""),
        )).flatten(),
      )
    })
  }
}
